"""Original seamless painted ground, shore and water maps. Offline only.
Run from the project root using Python 3 + NumPy + SciPy + Pillow.
"""
from math import cos, sin, pi
from pathlib import Path
import random

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

OUT = Path("assets/terrain")
OUT.mkdir(exist_ok=True)
rng = np.random.default_rng(1327)
rnd = random.Random(1327)


def noise(s, intervals, vertical=1.0):
    scale = (max(2, round(intervals * vertical)), intervals)
    lattice = rng.normal(size=scale).astype(np.float32)
    indices = np.indices((s, s), dtype=np.float32)
    indices[0] *= scale[0] / s
    indices[1] *= scale[1] / s
    return ndimage.map_coordinates(lattice, indices, order=2, mode="grid-wrap")


def colour(base, factor):
    return tuple(max(0, min(255, round(c * factor))) for c in base)


def pixels(data):
    return Image.fromarray(np.clip(data, 0, 255).astype(np.uint8))


def save(name, img):
    img.save(OUT / (name + ".png"), compress_level=6)


def patch(s, tones):
    """Blend warm and cool pigments in large brush strokes."""
    low = noise(s, 5)
    mid = noise(s, 18, 1.4)
    small = noise(s, 89, 1.4)
    dry = noise(s, 337, 1.5)
    tone = low * .29 + mid * .27 + small * .18 + dry * .1
    tone = tone + np.floor(tone * 3) * .073
    undercoat = np.stack([np.interp(tone, [-1.14, -.14, .82], [t[k] for t in tones])
                          for k in range(3)], axis=-1)
    return pixels(undercoat + rng.normal(0, 1.8, tone.shape)[:, :, None])


class Paint:
    def __init__(self, bitmap):
        self.img = bitmap
        self.draw = ImageDraw.Draw(bitmap, "RGBA")
        self.s = bitmap.width

    def dab(self, coords, rgb, alpha=255):
        # Wrap marks on the canvas boundary.
        x, y = coords[0]
        dx = (0, self.s) if x < 60 else (0, -self.s) if x > self.s - 60 else (0,)
        dy = (0, self.s) if y < 60 else (0, -self.s) if y > self.s - 60 else (0,)
        for a in dx:
            for b in dy:
                self.draw.polygon([(round(u+a), round(v+b)) for u, v in coords], rgb+(alpha,))

    def pebble(self, x, y, radius, color):
        n = rnd.randrange(5, 10)
        aspect = rnd.uniform(.38, .88)
        poly = []
        tilt = rnd.uniform(-.5, .5)
        for k in range(n):
            a = (k + rnd.random() * .6) * 2 * pi / n
            r = rnd.uniform(.83, 1.08) * radius
            poly.append((x + cos(a)*r, y + (sin(a)*aspect + tilt*cos(a))*r))
        self.dab([(u - .1*radius, v + max(1, .28*radius)) for u, v in poly], (62, 46, 34), 103)
        self.dab(poly, colour(color, .74))
        self.dab([(x+.86*(u-x), y+.75*(v-y)-.16*radius) for u,v in poly], color)
        self.dab(poly[(n*5)//8:] + [poly[0], (x,y)], colour(color, 1.21), 168)

    def leaf(self, x, y, length, angle, width, col, alpha):
        u, v = cos(angle), sin(angle)
        end = x + u*length, y + v*length
        left = x + u*length*.33 - v*width, y + v*length*.33 + u*width
        right = x + u*length*.55 + v*width, y + v*length*.55 - u*width
        self.dab([(x,y), left, end, right], col, alpha)
        self.dab([(x,y), right, end], colour(col, .76), alpha)


def heath():
    p = Paint(patch(1024, [(57, 82, 46), (113, 135, 61), (163, 165, 69)]))
    for _ in range(3800):
        x,y = rnd.random()*p.s, rnd.random()*p.s
        tint = rnd.choice([(88,101,43),(52,82,46),(139,168,69),(187,185,81),(228,205,121)])
        a = rnd.uniform(-pi, pi)
        for j in range(rnd.randrange(3, 10)):
            p.leaf(x+rnd.uniform(-13,13), y+rnd.uniform(-11,11),
                   rnd.uniform(4,17), a+rnd.uniform(-.8,.8), rnd.uniform(.7,2.3),
                   tint, rnd.randint(39,138))
    for _ in range(130):
        x,y = rnd.random()*p.s, rnd.random()*p.s
        for j in range(rnd.randint(3,6)):
            p.leaf(x,y,rnd.uniform(6,13),j*1.3,rnd.uniform(2,4.4),rnd.choice(
                [(129,153,63),(171,181,79),(71,113,57)]),168)
    for _ in range(39):
        p.leaf(rnd.random()*p.s,rnd.random()*p.s,rnd.uniform(7,18),rnd.random()*6.3,
               rnd.uniform(2,5),(179,138,58),198)
    save("prado",p.img)


def earth():
    p = Paint(patch(1024, [(115,82,59),(173,130,88),(201,155,102)]))
    for _ in range(11400):
        x,y = rnd.random()*p.s, rnd.random()*p.s
        p.leaf(x,y,rnd.uniform(3,23),rnd.uniform(-.32,.32),rnd.uniform(.3,3.7),
               rnd.choice([(88,54,37),(239,194,132),(178,109,63)]),rnd.randint(16,54))
    for _ in range(1330):
        x,y = rnd.random()*p.s, rnd.random()*p.s
        tint = rnd.choice([(156,126,94),(161,120,78),(204,165,121),(190,157,109),(137,112,82)])
        p.pebble(x,y,1+rnd.random()**4*7,tint)
    for _ in range(61):
        x,y = rnd.random()*p.s, rnd.random()*p.s
        p.leaf(x,y,rnd.uniform(6,30),rnd.random()*pi,1,(237,192,121),160)
    save("trilha",p.img)


def shore():
    p = Paint(patch(1024, [(66,53,42),(112,95,72),(167,139,101)]))
    for _ in range(5500):
        x,y = rnd.random()*p.s, rnd.random()*p.s
        tint = rnd.choice([(152,136,118),(101,100,91),(168,148,118),(126,131,119),(119,104,82)])
        p.pebble(x,y,2+rnd.random()**2*12,colour(tint,rnd.uniform(.82,1.14)))
    save("cascalho",p.img)


def weather():
    size = 512
    wind = sum([a*noise(size,n) for a,n in [(1,6),(.54,13),(.27,26),(.16,52),(.1,104)]])
    current = .75*noise(size,12,2.5)+.35*noise(size,23,3)+.15*noise(size,56,2.8)
    v, u = np.gradient(current)
    save("fluxo",pixels(np.stack((128+wind*46,128+u*505,128+v*236),-1)))


if __name__ == "__main__":
    weather()
    heath()
    earth()
    shore()
