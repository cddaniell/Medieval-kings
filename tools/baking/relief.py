"""Original synthetic shaded relief for the Council. One unit per chart pixel.
Run from the project root with numpy, scipy and Pillow, all build-time only.
"""
from pathlib import Path
import numpy as np
from scipy.ndimage import zoom, gaussian_filter
from PIL import Image
rng=np.random.default_rng(5234)
w,h=1712,1072
y,x=np.mgrid[0:h,0:w]/2
def noise(step):
    m,n=h//step,w//step
    return zoom(rng.standard_normal((m,n)),(h/m,w/n),order=3)
def hill(a,b,s,t):
    return np.exp(-(((x-a)/s)**2+((y-b)/t)**2))
broad,small,detail=noise(70),noise(17),noise(4)
f=broad*.67+small*.32+detail*.14
ridge=hill(585,50,245,119)+hill(785,170,101,101)+hill(48,500,142,94)+hill(55,0,86,104)
foothills=hill(400,497,170,66)+hill(695,253,146,71)+hill(66,265,87,156)
rock=(1-np.abs(noise(104)+.45*f)*.43)**2
elev=19*ridge*(1+rock)+foothills*6+f*2.5+noise(175)*2
wood=(noise(83)*.7+.2*small+.05*detail+hill(270,50,155,45)+hill(519,322,70,67)+hill(137,395,65,66)+.5*foothills>.75)&(elev<21)
elev+=wood*(1.73+noise(8)*.95)
col=np.array([[117,136,68],[181,170,94],[105,128,72],[84,105,75],[118,113,92],[190,177,154],[235,230,209]])
color=np.stack([np.interp(elev,[-11,-3,5,13,21,29,34],c) for c in col.T],axis=2)
color[wood]=[46,81,53]
dy,dx=np.gradient(gaussian_filter(elev,1.2))
light=np.clip(.98+(dy+.65*dx)*1.28+.065*f+.045*rng.standard_normal((h,w)),.44,1.41)
illum=gaussian_filter(elev,8)
light*=np.clip(1+.06*(elev-illum),.81,1.07)
rgb=color*light[:,:,None]
border=np.clip(np.minimum.reduce((y,x,536-y,856-x))/45,0,1)
rgb*=.64+.36*border[:,:,None]**.62
Image.fromarray(np.uint8(np.clip(rgb,0,255))).save(Path('assets/interface/relief.png'))
