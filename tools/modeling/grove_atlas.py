"""Procedural foliage atlas for Kings Medieval. Run with Python 3, Pillow and NumPy.

Draws foliage sprays, bark, cereals and grasses from strokes in a fresh canvas.
All key positions are in atlas pixels. Use the UV rectangles in grove.gd.
"""
import math as m
from pathlib import Path
import random
import numpy as np
from PIL import Image, ImageDraw

S = 3
OUT = Path(__file__).resolve().parents[2] / "assets/vegetation/grove.png"
rng = random.Random(1379)
rand, gauss = rng.uniform, rng.gauss
atlas = Image.new('RGBA', (1024*S, 1024*S))
draw = ImageDraw.Draw(atlas)


def color(base, v=1):
    return tuple(min(255, max(0, round(a*v))) for a in base)


def coords(points):
    return [(round(x*S), round(y*S)) for x, y in points]


def poly(points, c):
    draw.polygon(coords(points), fill=c)


def stroke(points, c, width):
    draw.line(coords(points), fill=c, width=max(1, round(width*S)), joint='curve')


def mix(a, b, t):
    return tuple(x+(y-x)*t for x, y in zip(a,b))


def shifted(p, angle, length):
    return p[0]+length*m.cos(angle), p[1]+length*m.sin(angle)


def bough(p, q, r, size, tone=1.0):
    for i in range(16):
        a, b, c = i/16, (i+1)/16, (i+2)/16
        curve = [mix(mix(p,q,t),mix(q,r,t),t) for t in [a,b,c]]
        width = size*(1-a*0.74)
        stroke(curve, color((75,53,31),tone), width)
        stroke([(x-width*0.24,y-width*0.1) for x,y in curve],color((138,91,52),tone),width*0.28)


def leaf(p, a, length, width, tint, lobed=False):
    # Accented upper face, darker folded side and a wash towards the tip.
    axis = (m.cos(a)*length,m.sin(a)*length)
    across = (-m.sin(a)*width,m.cos(a)*width)
    bend = rand(-0.48,0.48)
    def point(x,y):
        return (p[0]+axis[0]*x+across[0]*(y+bend*x*x),
                p[1]+axis[1]*x+across[1]*(y+bend*x*x))
    rim = [(0,0),(.3,.85),(.57,1),(.8,.6),(1,0)]
    if lobed:
        rim = [(0,0),(.22,.74),(.32,.54),(.42,.96),(.53,.68),(.69,.86),(.75,.46),(.87,.41),(1,0)]
    poly([point(x,y) for x,y in rim],color(tint,rand(.76,.92)))
    poly([point(x,-y) for x,y in rim],color(tint,rand(1.04,1.19)))
    if width>3:
        stroke([point(.12,0),point(.56,0),point(.94,0)],color(tint,1.26),0.49)


def broadleaf():
    origin = (255,496)
    bough(origin,(307,291),(229,115),8,0.88)
    centers = [
        (156,384),(320,389),(99,321),(399,335),(124,257),(349,270),
        (58,216),(428,201),(190,178),(314,158),(134,134),(364,111),
        (218,93),(273,69),(213,294),(229,352),(322,221),(159,218),
        (265,258),(235,173),(294,135),(278,332),(130,316),(377,196),
    ]
    shrubs=[]
    for j,center in enumerate(centers):
        x,y=center
        start=mix(origin,(258,126),.6*(500-y)/385)
        angle=m.atan2(y-start[1],x-start[0])
        bend=mix(start,center,.5)
        bough(start, (bend[0]+rand(-17,17),bend[1]+rand(-8,35)), center,rand(2,4.2))
        for k in range(4):
            bearing=angle+rand(-1.26,1.26)
            tip=shifted(center,bearing,rand(15,45))
            tip=(min(465,max(47,tip[0])),min(420,max(55,tip[1])))
            shrubs.append((center,tip,angle,rand(.8,1.1)))
    for center,tip,a,tone in shrubs:
        bough(mix(center,(256,431),.19), center,tip,1.45)
        tint=rng.choice([(129,151,65),(152,164,64),(101,142,65),(114,145,51)])
        for j in range(16):
            x,y=mix(center,tip,rand(-.23,1.2))
            p=(min(470,max(41,x+gauss(0,11))),min(448,max(44,y+gauss(0,13))))
            angle=a+rand(-1.9,1.9)
            n=tone*(.64+j*.026)*(1-.0007*(p[1]-150))
            leaf(p,angle,rand(16,34),rand(4.7,10.2),color(tint,n),True)


def fir():
    # The edge planes hang slightly lower than the branch midrib.
    base=(768,493)
    stem=(775,44)
    bough(base,(806,332),stem,6)
    for side in [-1,1]:
        for j in range(13):
            start=mix(base,stem,.085+.064*j)
            tip=shifted(start,-1.57+side*rand(.76,1.35),rand(126,184)*(1-j*.043))
            tip=(min(962,max(575,tip[0])),max(73,tip[1]))
            mid=mix(start,tip,.5)
            bough(start,(mid[0],mid[1]-17),tip,3.1)
            for k in range(9):
                p=mix(start,tip,(k+1)/10)
                angle=-1.57+side*rand(.5,1.2)+(-.7 if k%2 else .62)
                end=shifted(p,angle,rand(53,95)*(1-j*.035))
                end=(min(991,max(545,end[0])),max(41,end[1]))
                stroke([p,end],(52,76,50),1.85)
                tint=rng.choice([(64,99,70),(89,119,72),(70,110,83),(65,112,66)])
                for i in range(17):
                    q=mix(p,end,i/17)
                    side_angle=angle+(-1 if i%2 else 1)*rand(.49,1.18)
                    length=rand(15,25)*(1-0.028*i)
                    leaf(q,side_angle,length,rand(1.35,3.13),color(tint,(.6+.037*i)*rand(.7,1.34)))


def bark():
    # Anisotropic, continuous streaks and whorls in the sapwood.
    for birch in [False,True]:
        x=256*int(birch)
        tile=Image.new('RGB',(256*S,512*S))
        brush=ImageDraw.Draw(tile)
        u,v=np.meshgrid(np.arange(256*S)/S,np.arange(512*S)/S)
        rng2=np.random.default_rng(17)
        coarse = np.sin(u*.066+np.sin(v*.054))
        fine = np.sin(u*.37+np.sin(v*.12+u*.08)+np.cos(v*.043))
        n = .19*coarse+.071*fine+.028*np.sin(u*4+v*.16)+rng2.normal(0,.03,coarse.shape)
        if birch: n *= .55
        base=np.array([186,176,143] if birch else [106,73,48])
        tile.paste(Image.fromarray(np.clip((1+n[:,:,None])*base,0,255).astype('uint8')))
        angle = m.pi*.02 if birch else m.pi*.5
        dark = (76,58,43) if birch else (73,47,30)
        for i in range(470 if birch else 720):
            start=(rand(-14,270),rand(-62,520))
            angle_j=angle+rand(-.11,.11)
            size=rand(3,32) if birch else rand(11,118)
            path=[start]
            for j in range(6):
                path.append(shifted(path[-1],angle_j+gauss(0,.19),size/6))
            width=rand(.4,2.3)
            brush.line(coords([(p[0]+width,p[1]-.8) for p in path]),
                       fill=color(base,rand(1,1.32)),width=int(width*S*.77))
            brush.line(coords(path),fill=color(dark,rand(.69,1.49)),width=round(width*S))
        for i in range(9 if birch else 13):
            p=(rand(12,244),rand(10,486))
            radius=rand(2,9)
            ratio=rand(.49,.87) if birch else rand(1.13,2.9)
            for r in [1.33,1.05,.8,.57,.22]:
                path=[]
                for j in range(23):
                    a=m.tau*j/22
                    path.append((p[0]+r*radius*(m.cos(a)+m.sin(a)*.28),p[1]+ratio*r*radius*m.sin(a)))
                brush.line(coords(path),fill=color(dark,rand(.57,1.41)),width=round(S*rand(.5,2)))
            brush.polygon(coords(path),fill=color(dark,.68))
        atlas.paste(tile,(x*S,512*S))


def meadow():
    for cell in range(2):
        y=760+cell*256
        for j in range(74 if cell==0 else 39):
            cx=rand(552,728)
            h=rand(43,221) if cell==0 else rand(35,129)
            w=rand(2.8,7.2)
            dx=rand(-49,49)+(cx-640)*.24
            end=min(755,max(525,cx+dx))
            shade=rng.choice([(132,155,66),(156,158,65),(112,125,57),(162,163,69),(95,128,48)])
            for i in range(7):
                k=i/7
                f=(i+1)/7
                x=cx+(end-cx)*k**1.65
                nextx=cx+(end-cx)*f**1.65
                pts=[(x-w*(1-k),y-h*k),(x+w*(1-k),y-h*k),(nextx+w*(1-f),y-h*f),(nextx-w*(1-f),y-h*f)]
                poly(pts,color(shade,.57+.48*f))
                stroke(pts[1:3],color(shade,.67+.69*f),.55)
        if cell==1:
            for i in range(10):
                x=rand(561,723)
                base=(x,y)
                p=(x+rand(-22,20),y-rand(114,205))
                bough(base,mix(base,p,.66),p,2.2)
                for j in range(9):
                    center=(p[0]+j*.77,p[1]-j*3.2)
                    leaf(center,-1.57+(.42 if j%2 else -.32),rand(8,21),rand(1,2),color((218,193,117),rand(.74,1.15)))


def wheat():
    for i in range(12):
        x=784+17*i+rand(-4,4)
        base=(x,760)
        p=(x+rand(-6,7),rand(569,611))
        stem=color((215,164,70),rand(.8,1.17))
        stroke([base,p],stem,3)
        for j in range(4):
            q=mix(base,p,rand(.04,.84))
            end=(max(776,min(1014,q[0]+rand(-37,37))),q[1]-rand(21,59))
            mid=mix(q,end,.7)
            poly([q,(mid[0]-4,mid[1]-8),end,(mid[0]+2,mid[1])],color(stem,rand(.6,1)))
        for j in range(10):
            side=1 if j%2==0 else -1
            center=(p[0]+j*.33,p[1]-j*2.8)
            tip=(center[0]+side*7,center[1]-rand(14,21))
            stroke([center,tip],(240,202,117),.79)
            leaf(center,-1.57+side*.42,11.4,2.9,color((243,186,78),rand(.92,1.21)))


def hanging():
    for i in range(11):
        x=798+i*19
        base=(904,1015)
        p=(x,rand(814,927))
        bough(base,(x,975),p,2)
        for j in range(23):
            q=mix((x,968),p,j/23)
            leaf(q,-1.57+rand(-1.21,1.21),rand(14,27),rand(2.5,4.4),color((114,153,74),rand(.55,1.13)))


bark()
broadleaf()
fir()
meadow()
wheat()
hanging()
atlas.resize((1024,1024),Image.Resampling.LANCZOS).save(OUT)
