"""Original cast of The Living Valley.
Run from the project root: blender --background --factory-startup -t 2 --python-exit-code 1 --python tools/modeling/people.py
Z up, Y forward, dimensions in metres. All garment outlines, folds and embroidery
are built directly on the deformed surfaces, including their skin weights.
"""
import bpy, numpy as np, math, random, os, sys
from pathlib import Path
from math import cos,sin,sqrt,pi,exp,tau
from mathutils import Vector
from functools import lru_cache
ROOT = Path(__file__).resolve().parents[2]
BLENDS = ROOT / "art/source/blender"
ASSETS = ROOT / "assets/characters"
BLENDS.mkdir(exist_ok=True,parents=True)
ASSETS.mkdir(exist_ok=True,parents=True)
@lru_cache(None)
def rgb(c):
    return tuple(((int(c[i:i+2],16)/255+0.055)/1.055)**2.4 for i in [0,2,4])
def fade(a,b,t):
    if isinstance(a,str):a=rgb(a)
    if isinstance(b,str):b=rgb(b)
    return tuple(u*(1-t)+v*t for u,v in zip(a,b))
def shade(c,f):
    if isinstance(c,str): c=rgb(c)
    return tuple(min(1.,max(.0002,x*f)) for x in c)
def mix(a,b,t):return a+(b-a)*t
def clamp(t):return min(1,max(t,0))
def ramp(a,b,v):return clamp((v-a)/(b-a))
def norm(v):return Vector(v).normalized()

GOLD="d8a658"
LIGHT="ffe49b"
BRONZE="815231"
DARK="35211e"
LEATHER="6e3c22"
SEAM="a86b3e"
OAK="4b2b1f"
IVORY="e9cf9a"
LACE="baa577"
RED="8d2335"
RED_D="501c2c"
BLUE="254360"
BLACK="211920"

class Atelier:
    def __init__(self,name,person):
        self.name=name
        self.person=person
        self.rng=random.Random(678+person)
        self.hero=person==0
        self.female=person in [1,3,5]
        self.verts=[]
        self.faces=[]
        self.paint=[]
        self.uv=[]
        self.weights=[]
        self.bones={}
        self.skin=["c68259","d79573","b07454","cd805c","a26644","e5ad7e","cf845c"][person]
        self.hair=["462419","6c4122","683922","38231e","33201b","97552b","6f4f3b"][person]
        self.tunic=["294661","5a7768","a8642c","803744","456176","94733e","5c6144"][person]
        self.trims=["c6924a","d2ad63","d2b170","dfab69","b58d51","f5d699","a77747"][person]
        self.sign="Body"
        self.n=44 if self.hero else 32
        self.uniform=name.startswith(("levy","guard"))
        self.metal=False
        if self.uniform:
            self.tunic="a72936" if name.startswith("levy") else "265598"
            self.trims=GOLD if name.startswith("levy") else "ebe3c8"
    def pt(self,p,col,uv=(0,0),binding=None):
        if isinstance(col,str):col=rgb(col)
        if binding is None:binding=self.sign
        if callable(binding):binding=binding(p)
        if isinstance(binding,str):binding={binding:1}
        self.weights.append(binding)
        self.verts.append(tuple(p))
        self.paint.extend([*col,1])
        self.uv.append((uv[0]+(8 if self.metal else 0),uv[1]))
        return len(self.verts)-1
    def surface(self,steps,rows,evaluate,closed=True,flip=False):
        prev=[]
        for j in range(rows+1):
            row=[]
            for i in range(steps+int(not closed)):
                p,c,uv,w=evaluate(i/steps,j/rows)
                row.append(self.pt(p,c,uv,w))
            if j:
                for i in range(steps):
                    k=(i+1)%len(row)
                    face=(prev[i],prev[k],row[k],row[i])
                    self.faces.append(face[::-1] if flip else face)
            prev=row
    def form(self,outline,c,n=None,origin=(0,0,0),sculpt=None,closed=True):
        """Outline rings ascend from bottom to top. Optional x/y offsets and painted AO."""
        if n is None:n=self.n
        # Shape-preserving Hermite interpolation at the sculpted contours.
        # Retain the exact authored knots and avoid bulges on thin hems.
        if len(outline)>=5 and n>=10 and all(b[0]>a[0] for a,b in zip(outline,outline[1:])):
            rows=[(*p,*(0,0,1)[len(p)-3:]) for p in outline]
            outline=[rows[0]]
            def tangent(a,b):return 2*a*b/(a+b) if a*b>0 else 0
            for i,(a,b) in enumerate(zip(rows,rows[1:])):
                prev=rows[max(i-1,0)]
                nxt=rows[min(i+2,len(rows)-1)]
                mid=[]
                for j,(u,v) in enumerate(zip(a,b)):
                    offset=(tangent(u-prev[j],v-u)-tangent(v-u,nxt[j]-v))/8 if 0<j<5 else 0
                    mid.append((u+v)*.5+offset)
                outline.extend([mid,b])
        ox,oy,oz=origin
        def vertex(u,v):
            a=u*tau
            z,rx,ry,x,y,light=(*outline[round(v*(len(outline)-1))],0,0,1)[:6]
            if len(outline[round(v*(len(outline)-1))])<6:light=1.
            p=(rx*cos(a)+x+ox,ry*sin(a)+y+oy,z+oz)
            color=shade(c,light)
            if sculpt:p,color=sculpt(p,color,a,v)
            return p,color,(u*2,p[2]*2.4),None
        self.surface(n,len(outline)-1,vertex)
        if closed:
            for end,k in [(False,len(outline)),(True,1)]:
                start=len(self.verts)-k*n
                ids=tuple(range(start,start+n))
                self.faces.append(ids if end else ids[::-1])
    def gem(self,p,s,c,n=8,h=5,rot=None):
        """An ellipsoidal highlight, with hand-painted underside."""
        def vertex(u,v):
            a=u*tau
            t=(v-.5)*(pi-.04)
            q=Vector((cos(a)*cos(t)*s[0],sin(a)*cos(t)*s[1],sin(t)*s[2]))
            if rot:q=rot@q
            return Vector(p)+q,shade(c,.86+.24*sin(t)),(u,v),None
        self.surface(n,h,vertex)
    def cord(self,pts,radius,color,n=6,aspect=1,guide=(0,1,0)):
        """Tapered strokes along arbitrary 3D curves, used for yarn, hair and fingers."""
        if isinstance(radius,(float,int)): radius=[radius]*len(pts)
        pts=[Vector(p) for p in pts]
        if len(pts)>=4 and n>=6 and not isinstance(color,list):
            old,rad=pts,radius
            pts,radius=[old[0]],[rad[0]]
            for i,(a,b) in enumerate(zip(old,old[1:])):
                pts.extend([(.5625*(a+b)-.0625*(old[max(0,i-1)]+old[min(len(old)-1,i+2)])),b])
                radius.extend([.5*(rad[i]+rad[i+1]),rad[i+1]])
        axes=[]
        for i,p in enumerate(pts):
            t=norm(pts[min(i+1,len(pts)-1)]-pts[max(0,i-1)])
            side=norm(t.cross(Vector(guide)))
            if side.length_squared<.01:side=norm(t.cross(Vector((1,0,0))))
            if axes and side.dot(axes[-1][0])<0:side=-side
            axes.append((side,t.cross(side)))
        def f(u,v):
            i=round(v*(len(pts)-1))
            a=u*tau
            dx,dy=axes[i]
            col=color[i] if isinstance(color,list) else color
            q=pts[i]+radius[i]*(dx*cos(a)+dy*sin(a)*aspect)
            return q,shade(col,.94+.25*cos(a*2+.5)),(u*.25,v),None
        self.surface(n,len(pts)-1,f)
    def ring(self,center,rx,rz,r,col,segments=14):
        p=[Vector(center)+Vector((cos(tau*i/segments)*rx,0,sin(tau*i/segments)*rz)) for i in range(segments+1)]
        self.cord(p,r,col,5)
    def band(self,z,x,y,w,d,h,col,n=16,sign=None):
        self.form([(-h*.5,w*.96,d*.96,0,0,.52),(-h*.43,w,d,0,0,.88),(h*.43,w,d,0,0,1.2),(h*.5,w*.96,d*.96)],col,n,(x,y,z))
    def bone(self,name,center,parent):
        self.bones[name]=(center,parent)
    def rig(self):
        self.bone("Hips",(0,0,.928),None)
        self.bone("Spine",(0,0,1.04),"Hips")
        self.bone("Head",(0,.012,1.535),"Spine")
        for suffix in ["Front","Back"]:
            self.bone("Drape"+suffix,(0,0,.53),"Hips")
            self.bone("Edge"+suffix,(0,0,.32),"Hips")
        self.bone("Lids",(0,.098,1.700),"Head")
        self.bone("Brow",(0,.100,1.712),"Head")
        for side,s in [("L",1),("R",-1)]:
            self.bone("Thigh"+side,(s*.102,0,.928),"Hips")
            self.bone("Knee"+side,(s*.105,.013,.508),"Thigh"+side)
            self.bone("Foot"+side,(s*.105,0,.102),"Knee"+side)
            self.bone("Arm"+side,(s*.222,0,1.432),"Spine")
            self.bone("Elbow"+side,(s*.284,-.018,1.138),"Arm"+side)
            self.bone("Hand"+side,(s*.296,.032,.892),"Elbow"+side)
            self.bone("Fingers"+side,(s*.302,.037,.798),"Hand"+side)
        if self.hero:
            self.bone("Satchel",(-.102,-.253,.998),"Hips")
            self.bone("Mantle",(0,-.162,1.39),"Spine")
            self.bone("Hem",(0,-.29,.9),"Mantle")
    def stitch(self,a,b,lo,hi):
        def weight(p):
            t=ramp(lo,hi,p[2])
            return {a:1-t,b:t}
        return weight
    def legs(self,s):
        side="L" if s>0 else "R"
        x=s*.105
        self.sign=self.stitch("Knee"+side,"Thigh"+side,.46,.55)
        self.form([(.266,.057,.061),(.36,.064,.071,0,-.01),(.448,.056,.073),(.507,.061,.073,0,.007),(.53,.059,.073,0,.009,.62),(.58,.073,.085),(.74,.082,.089),(.781,.071,.07,0,-.008,.56),(.815,.054,.053)],"473740" if self.hero else "534335",12,(x,0,0))
        self.sign=self.stitch("Foot"+side,"Knee"+side,.07,.145)
        def wrinkle(p,c,a,v):
            z=p[2]
            t=sin(84*z+a*2.0)+.3*sin(40*z-a)
            return (p[0]+.004*cos(a)*t,p[1]+.003*sin(a)*t,p[2]+.008*sin(a*2+v*2)),shade(c,.92+.13*t)
        self.form([(.07,.063,.071),(.102,.054,.064),(.128,.06,.069),(.151,.055,.064),(.166,.062,.073),(.21,.058,.068),(.25,.067,.078),(.31,.076,.088,0,-.007),(.37,.077,.09,0,-.008)],OAK,12,(x,0,0),wrinkle)
        self.form([(.304,.081,.092,0,-.005,.45),(.31,.086,.1,0,-.005),(.357,.079,.094,0,-.005),(.37,.078,.09,0,-.005,.83),(.372,.071,.085,0,-.005)],LEATHER,12,(x,0,0),wrinkle)
        if self.hero:
            self.band(.28,x,-.007,.08,.092,.021,DARK,14)
            self.gem((x+s*.078,-.005,.281),(.008,.014,.011),BRONZE)
        self.sign="Foot"+side
        self.form([(.004,.067,.153,0,.078),(.017,.07,.155,0,.078),(.027,.069,.153,0,.078)],DARK,14,(x,0,0))
        self.form([(.023,.068,.151,0,.079,.65),(.046,.068,.15,0,.079),(.063,.063,.143,0,.073,1.22),(.081,.061,.112,0,.044),(.103,.057,.066,0,.01),(.117,.052,.057)],OAK,14,(x,0,0))
    def arm(self,s):
        side="L" if s>0 else "R"
        self.sign=self.stitch("Elbow"+side,"Arm"+side,1.079,1.195)
        def wrinkle(p,c,a,v):
            z=p[2]
            t=sin(a*5+v*3)+.42*sin(a*9-2.6*v)+.39*sin(z*50+a*2)
            return (p[0]+.005*t*cos(a),p[1]+.005*t*sin(a),z+.005*sin(2*a+v*2)),shade(c,.88+.17*t)
        self.form([(1.05,.058,.07,s*.288,-.015,.48),(1.084,.073,.076,s*.284,-.013),(1.124,.066,.074,s*.282,-.022,.76),(1.142,.075,.078,s*.281,-.017),(1.16,.066,.074,s*.277,-.016,.62),(1.21,.071,.081,s*.265,-.016),(1.28,.074,.088,s*.252,-.009),(1.37,.082,.094,s*.238,0),(1.43,.085,.101,s*.217,0),(1.48,.064,.085,s*.206,.002),(1.506,.025,.042,s*.196,0)],"505767" if self.uniform else self.tunic,22 if self.hero else 18,sculpt=wrinkle)
        self.sign="Arm"+side
        if self.hero:
            self.band(1.12,s*.282,-.017,.079,.083,.091,BLUE,14)
            self.band(1.093,s*.282,-.017,.082,.086,.006,self.trims,14)
        self.sign="Elbow"+side
        self.form([(.866,.039,.044,s*.294,.038),(.93,.044,.046,s*.295,.023),(1.018,.053,.059,s*.289,.003),(1.084,.058,.061,s*.286,-.014)],"4b3930" if self.uniform else self.skin,16)
        if self.uniform:
            for z,r in [(.92,.052),(1.037,.064)]:
                self.band(z,s*.294,.023-(z-.92)*.21,r,r+.005,.022,BRONZE,14)
        if self.hero:
            self.band(.914,s*.297,.034,.047,.054,.043,OAK,12)
            self.band(.912,s*.297,.034,.048,.055,.013,SEAM,12)
        else:
            self.band(1.063,s*.286,-.012,.074,.081,.059,IVORY,10)
        self.sign="Hand"+side
        self.form([(.794,.021,.041),(.83,.027,.05),(.869,.026,.046),(.907,.033,.039)],self.skin,9,(s*.296,.04,0))
        self.sign=self.stitch("Fingers"+side,"Hand"+side,.778,.813)
        for j in range(4):
            y=.072-.022*j
            length=[.066,.073,.065,.053][j]
            self.cord([(s*.302,y,.826),(s*.307,y,.792),(s*.302,y,.813-length),(s*.292,y,.805-length)], [.014,.011,.011,.006],self.skin,6)
        self.sign="Hand"+side
        self.cord([(s*.293,.073,.867),(s*.285,.099,.83),(s*.276,.104,.806)],[.022,.018,.011],self.skin,7)
    def torso(self):
        self.sign=self.stitch("Hips","Spine",1.02,1.18)
        self.form([(1.414,.079,.087),(1.508,.07,.081),(1.56,.056,.066),(1.645,.061,.073)],self.skin,12)
        def blouse(p,c,a,v):
            f=sin(a*9-v*1.7)+.3*sin(a*19+v*.7)
            if not self.hero and not self.uniform and self.person in [1,4,6]:
                # Woven yoke follows the blouse exactly, including the shoulder seam.
                neck=ramp(1.448,1.463,p[2]-.017*sin(a))
                c=fade(c,"ceba93" if self.female else "725341",neck)
            # Under the metal gorget the gambeson tapers below its rolled rim.
            trim=1-.16*ramp(1.385,1.45,p[2]) if self.uniform else 1.
            return ((p[0]+.007*cos(a)*f)*trim,(p[1]+.008*sin(a)*f)*trim,p[2]+.009*sin(a*3.0-v*.6)),shade(c,.94+.095*f)
        self.form([(.99,.18,.132),(1.055,.17,.135,0,0,.6),(1.083,.192,.145,0,0,1.12),(1.109,.174,.134,0,0,.7),(1.149,.177,.13),(1.24,.187,.137),(1.347,.209,.151,0,.008),(1.433,.237,.14,0,0,.96),(1.482,.227,.122,0,0,.73),(1.524,.107,.097)], self.tunic,self.n,sculpt=blouse)
        self.band(1.531,0,0,.093,.093,.046,IVORY,16)
        for side in [-1,1]:
            self.cord([(side*.077,.079,1.51),(side*.048,.131,1.456),(side*.013,.161,1.389)],.009,self.trims,5)
        self.sign="Hips"
        # The apron and facing are panels in the SAME cloth. Duplicate only the
        # colour at a seam, never the surface. Shared vertices deform identically.
        long = self.female and not self.uniform
        apron = long or (not self.uniform and self.person==4)
        rows=[(.667,.254,.227),(.678,.253,.227),(.691,.252,.226),
              (.754,.246,.211),(.831,.236,.195),(.902,.224,.174),
              (.961,.206,.163),(1.016,.180,.137),(1.044,.175,.134)]
        if long:
            rows=[(.319,.312,.294),(.334,.313,.295),(.36,.311,.292),
                  (.438,.302,.288),(.513,.299,.287),(.531,.297,.284),
                  (.555,.295,.28),(.62,.287,.27),(.705,.273,.25),
                  (.775,.256,.229)]+rows[4:]
        n=48
        nodes={}
        def cloth(i,j,region):
            key=(i%n,j,region)
            if key in nodes:return nodes[key]
            a=(i%n)*tau/n
            z,rx,ry=rows[j]
            f=sin(10*a-z*3.1)+.32*sin(16*a+z*4)
            wave=ramp(1.018,.76,z)
            x=(rx+.008*f*wave)*cos(a)
            y=(ry+.01*f*wave)*sin(a)
            pos=(x,y,z+.006*sin(4*a-z)*wave)
            if long:
                low=ramp(.60,.37,z)
                t=ramp(.997,.547,z)
                front=ramp(-.16,.16,y)
                weights={"Hips":1-t}
                for suffix,share in [("Front",front),("Back",1-front)]:
                    weights["Drape"+suffix]=t*share*(1-low)
                    weights["Edge"+suffix]=t*share*low
            else:
                t=ramp(.971,.759,z)*(.92 if not self.uniform else .81)
                left=ramp(-.085,.085,x)
                weights={"Hips":1-t,"ThighL":t*left,"ThighR":t*(1-left)}
            col=[self.tunic,IVORY if long else LEATHER,self.trims][region]
            nodes[key]=self.pt(pos,shade(col,(.88+.15*f)*(.8 if j==0 else 1)),(i*2/n,z*2.4),weights)
            return nodes[key]
        for j in range(len(rows)-1):
            for i in range(n):
                panel=apron and 5<=i<19 and rows[j][0]>=(.513 if long else .691)
                region=1 if panel else (2 if (self.hero or self.uniform) and j==1 else 0)
                self.faces.append(tuple(cloth(u,v,region) for u,v in [(i,j),(i+1,j),(i+1,j+1),(i,j+1)]))
        self.sign="Hips"
        self.band(1.038,0,0,.201,.16,.077,OAK,24)
        if self.hero:
            for z in [1.009,1.066]:self.band(z,0,0,.204,.163,.005,SEAM,24)
        self.ring((0,.165,1.039),.043,.036,.006,GOLD if self.hero else BRONZE,12)
        self.cord([(0,.167,1.04),(.048,.169,1.04)],.004,BRONZE,6)
        for s in [-1,1]:
            self.band(1.038,s*.119,.129,.012,.014,.081,LEATHER,6)
        # leather purse on left belt
        if self.hero or self.uniform:return
        purse=len(self.verts)
        self.form([(.856,.025,.024),(.866,.065,.05),(.902,.081,.064),(.98,.068,.06),(1.007,.054,.042)],LEATHER,12,(-.224,.013,0))
        self.form([(.931,.072,.056),(.968,.077,.065),(1.006,.064,.054),(1.025,.042,.031)],SEAM,10,(-.23,.009,0))
        self.gem((-.305,.006,.951),(.006,.011,.011),GOLD)
        for i in range(purse,len(self.verts)):
            x,y,z=self.verts[i]
            self.verts[i]=(-.149+.48*(x+.224)+.52*y,.141-.52*(x+.224)+.48*y,1.03+(z-1.03)*.85)
    def face(self):
        self.sign="Head"
        start=len(self.verts)
        # Width at the jaw, mouth fullness, eye spacing, nose projection and age.
        jaw,mouth,spacing,bridge,age=[
            (1.08,1,.96,1.00,.36),(.95,1.12,.98,.85,.18),
            (1.14,.96,1.03,1.16,.61),(1.03,.95,.93,.90,.39),
            (1.10,1.13,.92,1.24,.79),(.94,1.03,1.05,.82,.28),
            (.97,.94,1.02,1.18,.97)][self.person]
        # Malar bones, eyesockets, temples, chin and brow are shaped on the skull.
        def sculpt(p,c,a,v):
            x,y,z=p
            f=max(0.,sin(a))**3
            cheek=exp(-((abs(x)-.057)/.03)**2-((z-1.679)/.024)**2)*f
            socket=exp(-((abs(x)-.039)/.029)**2-((z-1.703)/.014)**2)*f
            brow=exp(-((abs(x)-.037)/.036)**2-((z-1.721)/.016)**2)*f
            # Cheek plane, philtrum, shadow beneath the lip and tapered jaw.
            gum=exp(-((z-1.633)/.019)**2-(x/.033)**2)*f
            chin=exp(-((z-1.597)/.016)**2-(x/.032)**2)*f
            y+=cheek*.010-socket*.006+brow*.007+gum*.002+chin*.005
            x*=1-(.13 if self.female else .045)*ramp(1.69,1.58,z)
            c=shade(c,.76+.24*max(0,sin(a))+.045*cos(13*a)*f)
            blush=shade(fade(c,"b24736",cheek*.41),1-socket*.44+brow*.04)
            hollow=exp(-((z-1.652)/.025)**2-((abs(x)-.061)/.018)**2)*f
            fold=exp(-((abs(x)-.024-(1.65-z)*.37)/.006)**2-((z-1.64)/.023)**2)*f
            y-=age*(hollow*.007+fold*.003)
            return (x,y,z),shade(blush,1-age*(.21*fold+.16*hollow+.31*socket))
        self.form([(1.57,.022,.043,0,.051,.56),(1.582,.045,.07,0,.033,.81),
                   (1.602,.068,.082,0,.022,.92),(1.629,.078,.087,0,.018),
                   (1.659,.083,.092,0,.013),(1.681,.092,.098,0,.009,1.075),
                   (1.703,.092,.099,0,.006,.96),(1.723,.094,.102,0,.006,1.08),
                   (1.751,.095,.104,0,.003,1.13),(1.786,.083,.099,0,.002),
                   (1.816,.056,.074,0,-.002),(1.83,.014,.033)],self.skin,56 if self.hero else 40,sculpt=sculpt)
        # Nose bridge, alae, nostrils and restrained lip contour.
        self.form([(1.646,.008,.008,0,.11,.61),(1.655,.017,.016,0,.116,.8),
                   (1.662,.015,.022,0,.117,1.08),(1.673,.011,.014,0,.112),
                   (1.704,.009,.012,0,.101),(1.73,.014,.008,0,.102)],self.skin,18)
        lipcolor=fade(self.skin,"823f39",.63)
        self.cord([(-.029,.099,1.628),(-.009,.106,1.63),(0,.107,1.629),(.009,.106,1.63),(.029,.099,1.628)],
                  [.001,.004,.003,.004,.001],lipcolor,5)
        self.cord([(-.024,.101,1.627),(0,.107,1.622),(.024,.101,1.627)],[.001,.005,.001],fade(lipcolor,self.skin,.37),6)
        self.cord([(-.028,.1,1.627),(0,.11,1.626),(.028,.1,1.627)],.0016,"6a3128",4)
        for s in [-1,1]:
            self.gem((s*.016,.114,1.655),(.008,.01,.006),self.skin,7,4)
            self.gem((s*.012,.124,1.653),(.004,.003,.002),"5f392d",6,3)
            self.sign="Lids"
            # almond shaped eyes, irises, catchlights, upper lid and expressive brows
            self.gem((s*.038,.093,1.701),(.017,.009,.0066),"cdb79d",14,8)
            self.cord([(s*.019,.1,1.696),(s*.033,.101,1.694),(s*.046,.099,1.694),(s*.056,.094,1.7)],
                      [.001,.0028,.0026,.001],shade(self.skin,.87),6)
            self.cord([(s*.017,.1,1.7),(s*.029,.101,1.709),(s*.042,.098,1.711),(s*.056,.092,1.704)],
                      [.002,.004,.004,.002],shade(self.skin,.8),7)
            self.gem((s*.037,.101,1.701),(.006,.0025,.006),["3a4734","444429","3a2827"][self.person%3],8,4)
            self.gem((s*.037,.103,1.701),(.0032,.0011,.004),BLACK,6,3)
            self.gem((s*.037+.0019,.1045,1.703),(.0014,.00075,.0014),"fff7db",5,3)
            self.cord([(s*.017,.101,1.698),(s*.026,.104,1.706),(s*.04,.1015,1.708),
                       (s*.054,.095,1.706),(s*.061,.09,1.702)],[.001,.0017,.002,.0017,.0005],DARK,4)
            self.sign="Brow"
            self.cord([(s*.017,.109,1.72),(s*.032,.11,1.723),(s*.05,.101,1.726),(s*.069,.079,1.716)],
                      [.0025,.004 if self.female else .006,.005,.001],self.hair,6)
            self.sign="Head"
            self.gem((s*.091,.001,1.667),(.017,.017,.034),shade(self.skin,.78),7,5)
            self.gem((s*.096,.013,1.671),(.010,.006,.023),fade(self.skin,"974439",.7),7,4)
            if self.hero:
                self.cord([(s*.099,.012,1.65),(s*.104,.012,1.673),(s*.101,.012,1.694),(s*.094,.011,1.697)],.004,self.skin,5)
        if self.person in [0,2,6]:
            # Blend the roots into a continuous band under the jaw.
            def stubble(u,v):
                a=(u-.5)*3.08
                r=abs(sin(a))
                z=mix(1.559+.077*r**1.7,1.608+.072*r*r,v)
                return (.085*sin(a),.106*cos(a)+.003,z),shade(self.hair,.6+.25*v),(u,v),None
            self.surface(30,4,stubble,False,True)
            for i in range(29):
                a=(i-14)*.105
                p0=(.086*sin(a),.105*cos(a)+.004,1.602+.08*abs(sin(a))**2)
                p1=(.083*sin(a),.106*cos(a)+.006,1.578+.07*abs(sin(a))**1.4)
                p2=(.079*sin(a),.093*cos(a)+.007,1.547+.078*abs(sin(a))**1.7+.01*self.rng.random())
                self.cord([p0,p1,p2],[.008,.014,.004],shade(self.hair,.7+.65*self.rng.random()),6,.64)
            for s in [-1,1]:
                self.cord([(0,.109,1.639),(s*.016,.111,1.639),(s*.03,.103,1.631),(s*.041,.099,1.615)],[.005,.009,.008,.002],self.hair,7)
            self.gem((0,.095,1.57),(.036,.015,.037),self.hair)
        # Deform attached details with the same continuous field as the skull.
        for i in range(start,len(self.verts)):
            x,y,z=self.verts[i]
            front=ramp(.04,.10,y)
            x*=1+(jaw-1)*ramp(1.682,1.592,z)
            x*=1+front*((mouth-1)*exp(-((z-1.627)/.016)**2)
                        +(spacing-1)*exp(-((z-1.703)/.024)**2))
            y+=(bridge-1)*max(0,y-.105)*exp(-((z-1.665)/.025)**2)
            z+=front*.003*(self.person%3-1)*ramp(.012,.055,abs(x))*exp(-((z-1.723)/.012)**2)
            self.verts[i]=(x,y,z)
        if not self.uniform:self.locked_hair()
    def locked_hair(self):
        # Separate groups of curled locks with darker roots and lighter ridges.
        c=self.hair
        def cap(p,col,a,v):
            x,y,z=p
            f=clamp((1.751-z)/.1)
            z+=(.094*sin(a)+.007*sin(7*a))*f
            return (x,y,z),col
        self.form([(1.659,.092,.101,0,-.002,.45),(1.718,.101,.115,0,-.004,.8),(1.768,.105,.117,0,-.004),
                   (1.816,.083,.095,0,-.008,1.23),(1.842,.024,.038,0,-.011,.96)],c,32,sculpt=cap)
        if self.person==3:
            self.gem((0,-.109,1.725),(.075,.074,.082),c,13,8)
            for i in range(7):
                self.gem((.018*sin(i*2.6),-.136,1.686-i*.041),(.031-.0016*i,.04-.002*i,.039),shade(c,.87+.16*(i%2)),7,4)
            self.band(1.433,0,-.133,.025,.032,.024,RED)
        if self.person in [1,2,4,5]:return
        for i in range(30 if self.hero else 23):
            a=i*tau/(30 if self.hero else 23)
            light=1 if self.person==6 else 1.18
            layer=shade(c,.8+.75*self.rng.random())
            def q(d,z,t):
                return (d*cos(a+t),1.15*d*sin(a+t)-.002,z)
            fall=.074*sin(a)+.008*sin(4*a+.8)
            p=[(.018,.003,1.853),q(.069,1.837+.004*sin(a*6),-.19),q(.102,1.803+.007*cos(a*3),-.14),q(.109,1.755+.58*fall,-.12),q(.102,1.711+.78*fall,.05),q(.105,1.688+.91*fall+.012*sin(a*9),.17)]
            self.cord(p,[.014,.021,.021,.024,.019,.001],layer,7,.53,(cos(a),sin(a)*1.1,.14))
            if self.hero:
                streaks=[Vector(v)+norm((cos(a),sin(a),.38))*.012 for v in p[1:-1]]
                self.cord(streaks,[.0012,.002,.002,.0006],shade(layer,1.89),4)
        if self.hero:
            # Deliberately loose ends over the nape.
            for j in range(12):
                a=-pi/2+(j-5.5)*.205
                p=[(.11*cos(a),.124*sin(a),1.719),(.104*cos(a-.07),.122*sin(a-.07),1.666),
                   (.093*cos(a+.095),.121*sin(a+.095),1.622),(.12*cos(a+.22),.136*sin(a+.22),1.599+.023*sin(j))]
                self.cord(p,[.019,.022,.018,.002],shade(c,.94+.78*self.rng.random()),7,.57,(cos(a),sin(a),.09))
    def hat(self):
        self.sign="Head"
        if self.person in [2,5]:
            # Flat brim, raised woven crown and coloured hat band.
            def straw(p,col,a,v):
                return (p[0],p[1],p[2]+.016*cos(2*a+.2)*(1-v)),shade(col,1+.09*sin(17*a))
            self.form([(1.749,.096,.11,0,0,.5),(1.731,.21,.214,0,0,.72),(1.739,.215,.218),(1.749,.213,.217),(1.769,.13,.135),(1.799,.114,.122),(1.875,.088,.1),(1.89,.076,.086),(1.9,.044,.054)],"d8aa62",25,sculpt=straw)
            self.band(1.796,0,0,.12,.128,.037,RED if self.female else LEATHER,21)
            self.band(1.782,0,0,.122,.13,.005,SEAM,21)
        elif self.person==1:
            def wrap(p,col,a,v):
                # Keep every fold above the brow at the front, behind the cheek at the sides.
                f=ramp(1.808,1.578,p[2])
                opening=ramp(.36,.81,sin(a))
                opening=opening*opening*(3-2*opening)
                pleat=.005*cos(14*a+.2)*f
                return (p[0]+pleat*cos(a),p[1]+pleat*sin(a),p[2]+f*(.181*opening-.074*max(0,-sin(a)))),shade(col,.83+.17*sin(a*14))
            self.form([(1.578,.12,.136),(1.706,.119,.13),(1.808,.114,.126),(1.844,.084,.095),(1.863,.023,.032)],"ceb895",56,sculpt=wrap)
            self.cord([wrap((.12*cos(a),.136*sin(a),1.578),IVORY,a,0)[0] for a in [tau*k/84 for k in range(85)]],.0035,"a68451",6)
            self.gem((0,-.109,1.644),(.06,.058,.044),IVORY)
        elif self.person==4:
            self.form([(1.737,.106,.123),(1.774,.115,.126),(1.833,.124,.13,-.014,-.017),(1.872,.088,.083,-.019,-.024),(1.886,.031,.03,-.021,-.021)],RED_D,16)
            self.band(1.763,0,0,.121,.132,.054,RED,18)
    @staticmethod
    def mantle(p):
        if p[2]>1.31:
            t=ramp(1.31,1.433,p[2])
            return {"Spine":t,"Mantle":1-t}
        t=ramp(1.017,.77,p[2])
        return {"Mantle":1-t,"Hem":t}
    @staticmethod
    def cape_point(u,v,offset=0):
        """A diagonally hanging sheet with the long corner folded back on the left."""
        sx=sin(u*34+v*1.7)+.45*sin(u*49-v*.8)
        ix=mix(-.343,.127,u)+.014*sx+.09*exp(-((u-.02)/.075)**2)
        x=mix(ix,mix(-.252,.205,u),v)
        hem=.842+.256*u+.038*sin(6*u)+.018*sin(17*u+.32)
        y=mix(-.267+.076*u,-.161+.026*(u-.5)**2,v)
        edge=cos(pi*.5*u)
        ridge=sin(17*u+v*2.5)*.72+sin(35*u+v*1.8)*.48+.16*sin(52*u+.1)
        y+=mix(.032,.013,v)*ridge
        y+=.021*exp(-((u-.031)/.052)**2)-.013
        y+=.033*max(0,-.69+u)*3
        y-=offset
        top=1.478+.018*sin(3*pi*u)
        z=mix(hem,top,v)
        return (x,y,z),ridge
    def cape(self):
        self.sign=self.mantle
        def cloth(lo,hi,c,lift):
            def f(u,t):
                v=mix(lo,hi,t)
                p,r=self.cape_point(u,v,lift)
                k=1-.34*r+.08*cos(u*11)+.11*t
                k*=1-.39*ramp(.72,.95,v)
                return p,shade(c,k),(u*1.46,v*1.45),None
            self.surface(46,max(1,round((hi-lo)*17)),f,False)
        cloth(0,1,RED,0)
        for lo,hi,c in [(0,.015,RED_D),(.016,.025,GOLD),(.024,.089,RED_D),(.089,.095,BRONZE)]:
            cloth(lo,hi,c,.003)
        for side in [0,1]:
            def line(u,v):
                p,r=self.cape_point(abs(side-(.006+.013*u)),v,.0025)
                return p,shade(GOLD,.82-.28*r),(u,v*2),None
            self.surface(1,18,line,False,bool(side))
        def hemstitch(a,b,k,r=.003,lift=.008):
            self.cord([self.cape_point(u,v,lift)[0] for u,v in a],r,b,k)
        for j in range(12):
            u=(j+.5)/12
            for side in [-1,1]:
                hemstitch([(u+.042*side,.058),(u+.026*side,.039),(u+.01*side,.065),(u,.079)],GOLD,4,.0021)
                hemstitch([(u+.029*side,.055),(u+.03*side,.067),(u+.017*side,.061)],GOLD,4,.0019)
            self.gem(self.cape_point(u,.047,.008)[0],(.003,.003,.004),LIGHT,5,3)
        # Gold wheat brocade, following the ridges of the velvet.
        def point(x,z,offset=.009):
            u=.646+x
            return self.cape_point(u,.48+z-x*.31,offset)[0]
        for side in [-1,0,1]:
            def stalk(t):
                return (.016*t+side*.168*t*t, mix(-.242,.259 if not side else .141,t))
            self.cord([point(*stalk(i/13)) for i in range(14)],.0029,LIGHT if side==0 else GOLD,5)
            for j in range(5):
                t=.461+.104*j
                u,v=stalk(t)
                for d in [-1,1]:
                    lean=side*.04+d*.028
                    stretch=.078-d*side*.026
                    start=point(u,v,.012)
                    mid=point(u+lean*.58,v+stretch*.43,.014)
                    end=point(u+lean,v+stretch,.013)
                    self.cord([start,mid,end],[.0019,.0071,.0007],[BRONZE,LIGHT if d==1 else GOLD,GOLD],5,.54)
            x,z=stalk(1.0)
            self.cord([point(x,z),point(x+side*.023,z+.03),point(x+side*.046,z+.066)],[.001,.006,.0002],GOLD,5)
            self.cord([point(-side*.013,-.179),point(side*.033,-.283)],[.003,.002],GOLD,5)
        self.cord([point(-.028,-.171,.016),point(.024,-.161,.016)],.004,LIGHT,6)
        self.satchel()
    def satchel(self):
        self.sign=self.stitch("Satchel","Spine",.964,1.32)
        # Outer strap passing over the right shoulder.
        p=[(.003,-.318,.936),(-.021,-.285,1.024),(.043,-.246,1.151),
           (.115,-.228,1.316),(.188,-.207,1.43),(.204,-.135,1.499),(.196,-.057,1.525),
           (.197,.052,1.514),(.151,.133,1.392)]
        self.cord(p,.028,OAK,9,.28)
        self.cord([(x,y-.004,z) for x,y,z in p],.025,LEATHER,9,.26)
        for side in [-1,1]:
            self.cord([(x+side*.019,y-.011,z-.008*side) for x,y,z in p[:5]],.0016,SEAM,4)
        self.cord([(.129,-.24,1.347),(.147,-.229,1.394)],.032,BRONZE,7,.29)
        self.cord([(.131,-.248,1.351),(.146,-.237,1.391)],.023,LEATHER,7,.23)
        self.sign="Satchel"
        bag=len(self.verts)
        def rectangular(p,c,a,v):
            x,y,z=p
            ca,sa=cos(a),sin(a)
            f=(abs(ca)**6+abs(sa)**6)**(-1/6)
            return (x*f-.16+(z-.852)*.114,y*f-.318+.011*ca,z+.01*ca),shade(c,.93+.069*sin(a*7-v))
        self.form([(.67,.102,.049,0,0,.54),(.683,.137,.068,0,0,.7),
                   (.7,.147,.072),(.849,.146,.071),(.913,.144,.066,0,0,.68),(.947,.121,.057)],LEATHER,24,sculpt=rectangular)
        self.form([(.785,.077,.05,0,-.035,.41),(.805,.124,.075,0,-.013,.81),
                   (.826,.139,.08,0,-.008),(.901,.145,.08,0,-.006),(.936,.143,.071),( .95,.117,.06)],"89512f",24,sculpt=rectangular)
        for s in [-1,1]:
            seam=[(-.168,-.406,.793),(-.17+s*.101,-.401+s*.009,.809),(-.162+s*.134,-.394+s*.01,.84),(-.155+s*.141,-.378+s*.01,.911)]
            self.cord(seam,.0034,SEAM,5)
            self.gem(seam[-2],(.007,.005,.007),BRONZE,6,4)
            self.cord([(-.178+s*.103,-.398+s*.012,.693),(-.174+s*.139,-.388+s*.012,.71),(-.171+s*.146,-.361+s*.012,.821)],.0024,SEAM,5)
        self.cord([(-.18,-.397,.728),(-.174,-.419,.773),(-.165,-.413,.853),(-.162,-.408,.879)],
                  [.011,.018,.018,.012],OAK,8,.35)
        self.ring((-.175,-.425,.789),.022,.013,.0033,GOLD,10)
        self.gem((-.167,-.422,.857),(.006,.003,.006),GOLD,6,4)
        self.cord([(-.176,-.429,.796),(-.177,-.429,.775)],.0027,LIGHT,5)
        self.ring((-.049,-.323,.944),.031,.023,.0056,BRONZE,10)
        for i in range(bag,len(self.verts)):
            x,y,z=self.verts[i]
            self.verts[i]=(-.08+.80*(x+.16),-.297+.84*(y+.318),.948+.78*(z-.948))
    def collar(self):
        self.sign="Spine"
        if self.hero:
            def pleats(p,c,a,v):
                r=sin(8*a+v*1.36)+.38*cos(15*a+2*v)
                t=sin(a)
                return (p[0]*(1-.184*cos(a)),p[1]+.006*r*t,p[2]+.018*cos(2*a)+.009*r+.033*cos(a)),shade(c,.9+.155*r)
            self.form([(1.374,.28,.162,0,0,.47),(1.396,.315,.184,0,0,.72),(1.432,.311,.176),(1.466,.291,.162,0,0,.85),
                       (1.502,.239,.141,0,0,1.1),(1.519,.125,.111),(1.535,.085,.096)],RED,40,sculpt=pleats)
            self.form([(1.391,.318,.187),(1.4,.319,.188)],GOLD,40,sculpt=lambda p,c,a,v:pleats(p,c,a,.16+v*.03),closed=False)
            # Folded hood trailing over the mantle.
            self.form([(1.348,.028,.033,0,-.209,.58),(1.369,.083,.045,0,-.205,.82),(1.381,.132,.055,0,-.194,1.08),(1.398,.161,.056,0,-.173,.64),(1.412,.183,.062,0,-.167),(1.428,.18,.049,0,-.167,.62),(1.458,.176,.06,0,-.155,1.16),(1.501,.148,.055,0,-.131),(1.54,.103,.05,0,-.095)],RED,24,sculpt=pleats)
            self.form([(1.455,.14,.119),(1.49,.184,.15),(1.531,.158,.121,0,0,.58),(1.541,.154,.13),(1.565,.126,.1),(1.573,.094,.084)],RED,28,sculpt=pleats)
            self.gem((0,.193,1.424),(.039,.014,.041),BRONZE,12,6)
            self.ring((0,.201,1.424),.034,.034,.005,GOLD)
            self.gem((0,.212,1.424),(.02,.011,.02),"497584",10,6)
            self.gem((-.006,.224,1.432),(.003,.001,.004),LIGHT)
            # Sash to the belt and edge stitching.
            self.cord([(-.207,.037,1.026),(-.14,.094,1.136),(-.06,.138,1.217),(.022,.155,1.289),(.141,.142,1.398)],
                      .029,OAK,8,.23)
    def kit(self):
        # Fittings and blade share the hand weights, including during uniform swaps.
        self.sign="HandR"
        x,z=-.284,.81
        self.cord([(x,-.077,z),(x,.121,z)],.016,OAK,9)
        self.metal=True
        self.gem((x,-.079,z),(.029,.022,.029),BRONZE,10,6)
        self.cord([(x,.138,z-.119),(x,.112,z),(x,.138,z+.119)],[.009,.018,.009],GOLD,8)
        def blade(u,v):
            w=[.028,.025,.018,.001][round(3*v)]
            y=[.115,.28,.696,.804][round(3*v)]
            return (x+.008*sin(u*tau),y,z+w*cos(u*tau)),("c6cacc" if u in (0,.5) else "7d8694"),(u,v),None
        self.surface(8,3,blade)
        self.metal=False
        self.sign="HandL"
        self.cord([(.377,.044,.884),(.308,.044,.839),(.306,.044,.784),(.377,.044,.736)],.017,LEATHER,8)
        def point(a,r,offset=0):
            return (.426-.047*r*r+offset,.044+.283*cos(a)*r,.834+.31*sin(a)*r)
        def disc(u,v):
            return point(tau*u,v),shade(self.tunic,1.2-.4*v),(u,v),None
        self.surface(32,5,disc)
        self.cord([point(tau*i/32,1) for i in range(33)],.016,OAK,7)
        self.cord([point(tau*i/32,.93,.007) for i in range(33)],.007,self.trims,6)
        for i in range(8):
            a=tau*i/8
            self.cord([point(a,r,.007) for r in [.13,.34,.6,.82]],[.014,.022,.014,.002],self.trims,6)
        self.metal=True
        self.gem((.426,.044,.834),(.046,.062,.062),"84827e",14,8)
        self.metal=False
    def livery(self):
        self.sign="Spine"
        self.form([(1.396,.232,.179,0,0,.54),(1.418,.245,.183),(1.455,.255,.174),(1.5,.192,.15),(1.556,.108,.113)],"464859",26)
        # Cloth insignia: an ear of grain for the valley, lozenge for the march.
        for s in [-1,1]:
            for z,y in [(1.185,.149),(1.236,.157),(1.287,.164)]:
                self.cord([(0,y,z),(s*.034,y-.001,z+.024),(s*.055,y-.004,z+.058)],[.003,.013,.001],self.trims,7,.4)
        self.cord([(0,.147,1.141),(0,.156,1.226),(0,.167,1.31),(0,.17,1.367)],[.003,.005,.012,.001],self.trims)
        self.sign="Head"
        def coif(p,c,a,v):
            t=clamp((1.762-p[2])/.19)
            return (p[0],p[1],p[2]+t*.19*max(0,sin(a))**.6),shade(c,1+.16*sin(25*a))
        self.form([(1.539,.107,.112),(1.619,.115,.122),(1.735,.113,.126),(1.81,.101,.12)],"434557",32,sculpt=coif,closed=False)
        self.metal=True
        self.form([(1.736,.118,.133,0,0,.45),(1.752,.121,.135),(1.8,.117,.127),(1.842,.102,.113),
                   (1.875,.077,.084),(1.898,.039,.044),(1.904,.006,.009)],"8b969e",32)
        if self.person%2:
            self.form([(1.728,.171,.185,0,0,.39),(1.734,.175,.188),(1.743,.171,.185),(1.777,.117,.131)],"7c838a",32,closed=False)
        self.band(1.767,0,0,.124,.138,.023,"90724d",32)
        for i in range(12):
            a=i*tau/12
            self.gem((.124*sin(a),.138*cos(a),1.768),(.004,.004,.004),LIGHT,6,4)
        self.metal=False
    def build(self):
        self.rig()
        for s in [-1,1]:
            start=len(self.verts)
            self.legs(s)
            for i in range(start,len(self.verts)):
                x,y,z=self.verts[i]
                scale=1-.105*ramp(.52,.32,z)
                self.verts[i]=(s*.105+(x-s*.105)*scale,y*scale,z)
            start=len(self.verts)
            self.arm(s)
            for i in range(start,len(self.verts)):
                x,y,z=self.verts[i]
                center=s*(.296-.076*ramp(1.12,1.445,z))
                self.verts[i]=(center+(x-center)*.88,y*.91,z)
        # Narrow soles, calves, hands and sleeves around their articulation axes.
        self.torso()
        self.face()
        if self.uniform:
            self.livery()
            self.kit()
        else:
            self.hat()
            if self.hero:self.cape()
            self.collar()
        # Fit all head-bound pieces together, including eyelids, hair and helmets.
        for i,w in enumerate(self.weights):
            if next(iter(w)) in ("Head","Lids","Brow"):
                x,y,z=self.verts[i]
                self.verts[i]=(x*.945,y*.955,1.68+(z-1.68)*.955)
        self.write()
    def write(self):
        scene=bpy.context.scene
        rig=bpy.data.armatures.new(self.name+"Skeleton")
        skeleton=bpy.data.objects.new(self.name+"Rig",rig)
        scene.collection.objects.link(skeleton)
        bpy.context.view_layer.objects.active=skeleton
        skeleton.select_set(True)
        bpy.ops.object.mode_set(mode='EDIT')
        for bone,(p,parent) in self.bones.items():
            b=rig.edit_bones.new(bone)
            b.head=p
            b.tail=Vector(p)+Vector((0,0,.094))
            if parent:b.parent=rig.edit_bones[parent]
        bpy.ops.object.mode_set(mode='OBJECT')
        rig.display_type='STICK'
        data=bpy.data.meshes.new(self.name+"Mesh")
        data.from_pydata(self.verts,[],self.faces,shade_flat=False)
        data.update()
        colors=data.color_attributes.new(name="Fresco",domain="POINT",type="FLOAT_COLOR")
        colors.data.foreach_set('color',self.paint)
        layer=data.uv_layers.new(name="Linho")
        layer.data.foreach_set("uv",[value for loop in data.loops for value in self.uv[loop.vertex_index]])
        material=bpy.data.materials.new(self.name+"Pigment")
        material.use_backface_culling=False
        material.use_nodes=True
        nodes=material.node_tree.nodes
        links=material.node_tree.links
        bsdf=nodes.get("Principled BSDF")
        bsdf.inputs["Roughness"].default_value=.86
        pigment=nodes.new("ShaderNodeVertexColor")
        pigment.layer_name="Fresco"
        pigment.location=(-310,291)
        links.new(pigment.outputs["Color"],bsdf.inputs["Base Color"])
        data.materials.append(material)
        obj=bpy.data.objects.new(self.name,data)
        scene.collection.objects.link(obj)
        obj.parent=skeleton
        groups={name:obj.vertex_groups.new(name=name) for name in self.bones}
        for i,weights in enumerate(self.weights):
            for name,weight in weights.items():
                if weight>.0001:groups[name].add([i],weight,'REPLACE')
        armature=obj.modifiers.new(name='Armature',type='ARMATURE')
        armature.object=skeleton
        obj.select_set(True)
        bpy.ops.export_scene.gltf(filepath=str(ASSETS/(self.name+".glb")),use_selection=True,export_format='GLB',
                export_animations=False,export_vertex_color='ACTIVE',export_skins=True,export_materials='EXPORT',
                export_yup=True,export_texcoords=True,export_normals=True)
        print(f"Exported {self.name}, {len(self.verts)} vertices {sum(len(p)-2 for p in self.faces)} triangles")
        bpy.ops.object.select_all(action='DESELECT')
        skeleton.location.x=self.person*1.05
def weave():
    """Seamless original textile value with warp, weft, spun fibres and tiny slubs."""
    n=512
    y,x=np.indices((n,n),dtype=np.float32)*(2*np.pi/n)
    rng=np.random.default_rng(816)
    a=0.
    for f,weight in [(1,.043),(2,.044),(3,.032),(7,.03),(12,.026),(19,.026),(26,.022),(35,.019),(71,.017)]:
        t=x*rng.integers(f,f*2)+y*rng.integers(-f,f+1)
        a+=weight*np.sin(t+np.sin(y*(f//2+1)))
    warp=np.sin(x*145+np.sin(y*3)*.64+np.sin(y*12)*.18)
    weft=np.sin(y*151+np.sin(x*4)*.45+np.sin(x*25)*.28)
    value=np.clip(.56+a*.5+(.025*warp+.029*weft)+warp*weft*.075+rng.normal(0,.053,(n,n)),0,1)
    rgba=np.stack((value,value,value,np.ones_like(value)),axis=-1)
    img=bpy.data.images.new('Tecido',width=n,height=n,alpha=False)
    img.colorspace_settings.name="Non-Color"
    img.pixels.foreach_set(rgba.astype(np.float32).ravel())
    img.filepath_raw=str(ASSETS/"weave.png")
    img.file_format="PNG"
    img.save()
    img.pack()
def main():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    weave()
    for i,name in enumerate(['founder','leonor','martim','ines','tome','beatriz','gil']):
        Atelier(name,i).build()
    for i in range(6):Atelier("levy"+str(i),i+1).build()
    for i in range(2):Atelier("guard"+str(i),6-i*3).build()
    bpy.context.preferences.filepaths.save_version=0
    bpy.ops.wm.save_as_mainfile(filepath=str(BLENDS/"people.blend"),compress=True)
if __name__=='__main__':main()
