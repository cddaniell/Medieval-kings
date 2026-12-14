"""Tileable numerical pigment, textile and cloud fields for shader lookups."""
from pathlib import Path
import numpy as np
from scipy.ndimage import map_coordinates
from PIL import Image

base = Path(__file__).resolve().parents[2] / 'assets'
random = np.random.default_rng(184)
n = 512
v,u = np.mgrid[0:n,0:n]/n
def field(x,y):
    return map_coordinates(random.normal(size=(y,x)),[v*y,u*x],order=3,mode="grid-wrap")
def field_at(data, xx, yy):
    return map_coordinates(data,[yy*n,xx*n],order=1,mode="grid-wrap")
def normalize(a):
    return a/a.std()
def fbm(scale, octaves=6):
    return normalize(sum(field(scale<<i,scale<<i)*.61**i for i in range(octaves)))
def store(name,*channels):
    a=np.stack(channels,-1).clip(0,1)
    Image.fromarray((a*255).astype('uint8')).save(base/name)

wash=fbm(7)
fine=fbm(73,3)
warp=field(3,6)*.009+field(5,24)*.003
grain=field_at(field(140,7),u+warp,v)
rings=np.sin(395*(u+warp)+field(19,4))
wood=.54+grain*.14+fine*.06+wash*.06-.24*(rings>.87)
stone=.5+wash*.12+fine*.14+field(30,70)*.062
fiber=.53+.075*wash+.08*fine+.084*np.cos(2*np.pi*u*121)*np.cos(2*np.pi*v*116)
store('materials/pigments.png',wood,stone,fiber)
cloud=fbm(6)
brush=field(12,36)*.25 +field(25,64)*.16 +field(40,165)*.075
star=np.zeros((n,n))
stars=random.choice(n*n,420,replace=False)
star.ravel()[stars]=random.random(420)**2
store('environment/clouds.png',.5+.205*cloud,.5+.16*(fbm(10)+brush),star)
