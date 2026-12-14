"""Kings Medieval - Fauna do vale.
Rebuild in Blender 4.3 with blender -b --factory-startup --python tools/modeling/fauna.py
Positive X is the muzzle, positive Z is up. Measurements in metres.
"""
import bpy
import math
import random
import pathlib
from mathutils import Vector
from math import sin, cos, pi

PROJECT = pathlib.Path(__file__).resolve().parents[2]
bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
scene.unit_settings.system = 'METRIC'
paint = bpy.data.materials.new('Gouache - Fauna')
paint.use_nodes = True
tree = paint.node_tree
bsdf = tree.nodes.get("Principled BSDF")
bsdf.inputs['Roughness'].default_value = 0.91
attr = tree.nodes.new('ShaderNodeVertexColor')
attr.layer_name = 'Colour'
attr.location.x = -360
tree.links.new(attr.outputs['Color'], bsdf.inputs['Base Color'])
roots = {}
rng = random.Random(624)
SIDES = (-1, 1)
INK = '281e21'
EYE = '160e0f'
GLOSS = 'fff3ce'
CREAM = 'ebdbbd'
CLOTH = '833c37'
DUSK = '433330'
BRASS = 'd09f4d'
LEATHER = '5b3829'
SADDLE = '905632'
UMBER = '683f2c'
STONE = '797066'
RUST = '9b4a21'
WHITE = 'efe8d8'
SAND = 'c0915b'
TOFFEE = 'a46e3e'

def tint(c):
    return Vector(tuple((int(c[i:i+2],16)/255)**2.2 for i in [0,2,4]))

class Form:
    """One painted draw surface for each independently moving region."""
    def __init__(self, name, parent, pivot=(0,0,0)):
        self.name, self.parent, self.pivot = name, parent, Vector(pivot)
        self.verts, self.cols, self.faces = [],[],[]

    def build(self):
        mesh = bpy.data.meshes.new(self.name)
        mesh.from_pydata(self.verts,[],self.faces)
        mesh.materials.append(paint)
        mesh.update()
        for p in mesh.polygons:
            p.use_smooth = True
        cols = mesh.color_attributes.new('Colour','FLOAT_COLOR','POINT')
        cols.data.foreach_set('color',[v for c in self.cols for v in (*c,1.0)])
        mesh.color_attributes.active_color = cols
        mesh.color_attributes.render_color_index = 0
        obj = bpy.data.objects.new(self.name,mesh)
        scene.collection.objects.link(obj)
        obj.parent = self.parent
        obj.location = self.pivot
        if self.parent.parent is not None:
            obj.location -= self.parent.location
        return obj

    def loft(self, profiles, color, n=10, shadow=.36, upper=None):
        path = [Vector(p[:3]) for p in profiles]
        base = len(self.verts)
        for i, (center, section) in enumerate(zip(path,profiles)):
            tangent = (path[min(i+1,len(path)-1)]-path[max(i-1,0)]).normalized()
            side = Vector((0,1,0)) if abs(tangent.y)<.95 else Vector((1,0,0))
            up = tangent.cross(side).normalized()
            lateral = up.cross(tangent)
            tone = tint(section[5] if len(section)>5 else color)
            for j in range(n):
                t = 2*pi*j/n
                v = lateral*sin(t)*section[3]+up*cos(t)*section[4]
                self.verts.append(tuple(center+v-self.pivot))
                a = ((v.normalized().z+1)*.5) if v.length>0 else 0.5
                dye = tone.lerp(tint(upper),a*a) if upper else tone
                self.cols.append(dye*rng.uniform(.93,1.06)*(1.0-shadow*(1.0-a)))
                if i:
                    a = base+(i-1)*n+j
                    b = base+(i-1)*n+(j+1)%n
                    self.faces.append((a,a+n,b+n,b))
        self.faces.append(tuple(range(base,base+n)))
        self.faces.append(tuple(range(len(self.verts)-1,len(self.verts)-1-n,-1)))

    def egg(self,p,r,c,n=8,tilt=0,upper=None):
        x,y,z = p
        u,v,w = r
        rings=[]
        for k in range(6):
            t = -pi/2+.11+(pi-.22)*k/5
            rings.append((x+u*sin(t)*cos(tilt),y,z+u*sin(t)*sin(tilt),v*cos(t),w*cos(t)))
        self.loft(rings,c,n,upper=upper)

    def curve(self,pts,c,n=6):
        self.loft([(*p[:3],p[3],p[3]) for p in pts],c,n,shadow=.22)

    def eyes(self,x,y,z,r):
        for s in SIDES:
            self.egg((x,s*y,z),(1.4*r,.62*r,1.08*r),INK,8)
            self.egg((x+.14*r,s*(y+.27*r),z),(r,.65*r,.95*r),EYE)
            self.egg((x+.49*r,s*(y+.88*r),z+.35*r),(.27*r,.14*r,.24*r),GLOSS,5)

    def hair(self, x,y,z,l,c,tip):
        for i in range(-2,3):
            t = math.sin(i*1.34)
            self.loft([(x,y+i*l*.03,z,.019*l,.061*l),
                (x-l*.12,y+i*l*.042,z-.26*l,.04*l,.098*l,c),
                (x-l*(.16+t*.025),y+i*l*.036,z-.73*l,.024*l,.058*l),
                (x-l*(.27-t*.025),y+i*l*.03,z-l*(.93+.06*t),.004*l,.015*l,tip)],c,7)

def species(name):
    root=bpy.data.objects.new(name,None)
    scene.collection.objects.link(root)
    root.empty_display_size=.1
    roots[name]=root
    return root

def horse():
    name='Courser'
    own=species(name)
    base = Form(name+'Trunk', own)
    # The horse's back dips towards the saddle and rises at the withers.
    coat='995532'
    bay='ae673d'
    base.loft([(-1.01,0,1.23,.09,.12),(-.95,0,1.25,.24,.25),(-.78,0,1.25,.327,.342),
        (-.58,0,1.24,.328,.352),(-.35,0,1.20,.295,.326),(-.08,0,1.18,.355,.343),
        (.19,0,1.20,.36,.392),(.4,0,1.24,.324,.414),(.59,0,1.24,.27,.35),(.75,0,1.25,.18,.19),(.78,0,1.27,.06,.09)],coat,16,.62,bay)
    for s in SIDES:
        base.egg((.42,s*.202,1.24),(.28,.128,.34),coat,10,.57,bay)
        base.egg((-.685,s*.17,1.205),(.335,.18,.366),coat,12,.28,bay)
    # Padded saddlecloth with a stitched edge, girth and stirrups.
    base.loft([(-.47,0,1.35,.295,.16),(-.44,0,1.35,.322,.20),(-.23,0,1.36,.343,.215),
        (.12,0,1.39,.372,.211),(.195,0,1.43,.287,.14)],CLOTH,14)
    base.loft([(-.41,0,1.49,.09,.08),(-.36,0,1.515,.23,.13),(-.23,0,1.52,.255,.092),
        (.055,0,1.55,.235,.072),(.13,0,1.585,.205,.119),(.19,0,1.555,.15,.058)],LEATHER,12,.56,SADDLE)
    for s in SIDES:
        base.loft([(-.473,s*.311,1.326,.012,.119),(-.435,s*.323,1.32,.031,.169),
                   (-.23,s*.351,1.319,.035,.165),(.088,s*.35,1.31,.03,.165),(.155,s*.335,1.369,.018,.111)],CLOTH)
        base.curve([(-.46,s*.343,1.43,.01),(-.448,s*.35,1.18,.012),(-.201,s*.388,1.166,.011),
                    (.09,s*.375,1.169,.012),(.136,s*.349,1.324,.013)],BRASS)
        base.curve([(.017,s*.226,1.581,.035),(.003,s*.384,1.29,.034),(.032,s*.312,.996,.037),
                    (.023,s*.12,.841,.042),(.027,0,.823,.039)],LEATHER,8)
        base.curve([(-.11,s*.25,1.568,.026),(-.134,s*.391,1.3,.024),(-.142,s*.387,1.139,.016)],SADDLE)
        base.curve([(-.137,s*.393,1.151,.011),(-.077,s*.393,1.096,.012),(-.079,s*.395,1.035,.011),
                    (-.187,s*.396,1.035,.012),(-.19,s*.394,1.09,.011),(-.137,s*.393,1.151,.011)],BRASS)
        base.egg((-.337,s*.352,1.302),(.047,.013,.047),BRASS)
    base.build()
    skull = Form(name+'Neck', own, (.43,0,1.384))
    skull.loft([(.382,0,1.34,.249,.232),(.56,0,1.451,.241,.31),(.699,0,1.591,.184,.291),
               (.812,0,1.744,.143,.226),(.974,0,1.881,.11,.163),(1.119,0,1.847,.095,.13)],coat,14,.55,bay)
    skull.loft([(.872,0,1.866,.072,.083),(.963,0,1.884,.131,.152),(1.062,0,1.846,.154,.194),
        (1.174,0,1.793,.144,.136),(1.273,0,1.671,.104,.115),(1.379,0,1.552,.116,.1,'755143'),
        (1.45,0,1.509,.113,.085,'514341'),(1.501,0,1.484,.057,.038,DUSK)],coat,14)
    skull.egg((1.343,0,1.471),(.132,.098,.065),'664634',10,-.4)
    skull.eyes(1.16,.132,1.839,.025)
    for s in SIDES:
        skull.loft([(.991,.083*s,1.94,.041,.048),(.998,.092*s,2.033,.043,.051),
                    (1.034,.117*s,2.144,.011,.009)],DUSK,9)
        skull.curve([(1.042,.101*s,2.006,.012),(1.047,.111*s,2.064,.021),(1.038,.117*s,2.119,.002)],SADDLE,6)
        skull.egg((1.43,.105*s,1.54),(.032,.013,.019),INK,7,-.72)
        skull.curve([(1.24,s*.112,1.864,.015),(1.143,s*.161,1.886,.023),(1.061,s*.164,1.876,.004)],bay)
        skull.curve([(1.492,.05*s,1.478,.004),(1.431,.071*s,1.461,.006),(1.354,.084*s,1.473,.003)],INK)
        skull.curve([(1.039,.073*s,2.024,.018),(1.018,.142*s,1.869,.017),(1.036,.151*s,1.757,.019),
                     (1.322,.118*s,1.542,.016)],LEATHER)
        skull.curve([(1.393,0,1.701,.019),(1.349,.115*s,1.628,.02),(1.318,.125*s,1.562,.02),
                     (1.277,.081*s,1.471,.019)],LEATHER)
        skull.egg((1.319,.126*s,1.557),(.029,.009,.031),BRASS)
        skull.egg((1.04,.157*s,1.76),(.022,.009,.022),BRASS)
    skull.loft([(.358,0,1.619,.035,.037),(.565,0,1.804,.104,.086),(.739,0,1.96,.095,.111),
               (.907,0,2.028,.096,.069),(1.104,0,2.018,.089,.042),(1.227,0,1.965,.043,.021)],INK)
    for i in range(14):
        f=i/14
        x=.39+f*.535
        z=1.692+.38*math.sin(f*1.44)
        skull.loft([(x,0,z-.048,.044,.033),(x-.017,.075,z-.034,.036,.056),
                    (x-.052,.166,z-.154,.03,.059),(x-.089,.187,z-.275+.036*sin(i*2.1),.009,.01)],INK if i%3 else DUSK,6)
    skull.build()
    tail=Form(name+'Tail',own,(-.946,0,1.441))
    tail.hair(-.935,0,1.464,1.282,INK,DUSK)
    tail.build()
    for s in SIDES:
        for k in (0,1):
            x=.485 if k==0 else -.644
            y=s*.179
            pivot=(x,y,1.182)
            legid='FL' if (s,k)==(-1,0) else 'FR' if k==0 else 'HL' if s<0 else 'HR'
            leg=Form(name+legid,own,pivot)
            if k==0:
                knee=(.506,y,.58)
                leg.loft([(.51,y,1.31,.12,.16),(.47,y,1.063,.134,.155),(.423,y,.88,.101,.132),(.477,y,.697,.066,.073),(*knee,.063,.066,DUSK)],coat,10)
            else:
                knee=(-.803,y,.546)
                leg.loft([(-.693,y,1.45,.121,.193),(-.664,y,1.238,.18,.243),(-.614,y,1.02,.146,.214),(-.62,y,.861,.128,.173),
                          (-.737,y,.707,.089,.106),(*knee,.07,.074,DUSK)],coat,12)
            shin=Form(name+legid+'Shin',leg.build(),knee)
            x=knee[0]
            sock = CREAM if s+(k*2)==1 else INK
            shin.loft([(x,y,knee[2]+.063,.042,.045),(x,y,knee[2],.069,.069),(x-.009,y,.43,.049,.053),
                       (x-.025,y,.284,.044,.043),(x-.026,y,.228,.054,.066,sock),(x+.014,y,.111,.049,.064,sock)],DUSK,9)
            shin.loft([(x+.017,y,.135,.054,.068),(x+.035,y,.045,.079,.106),(x+.035,y,.005,.077,.108)],INK,10)
            shin.build()

def fowl(name, duck=False, goose=False):
    own=species(name)
    barrel=Form(name+'Trunk',own)
    coat,cap,wing=(('d8cec2','125342','72644e') if duck else
                  ('ebe5d8','f9f1e1','b9af9d') if goose else ('a75025','d6803c','7a361f'))
    if duck or goose:
        barrel.loft([(-.36,0,.099,.016,.015,INK),(-.28,0,.081,.065,.045,DUSK),
                     (-.2,0,.048,.112,.086),(-.063,0,.043,.132,.121),(.106,0,.062,.119,.113),
                     (.203,0,.091,.086,.09,UMBER if duck else CREAM),(.235,0,.101,.05,.035)],coat,12)
        if duck: barrel.egg((.132,0,.092),(.134,.119,.108),UMBER,10,0,RUST)
        for s in SIDES:
            barrel.loft([(-.325,s*.061,.11,.012,.014,INK),(-.21,s*.083,.121,.035,.038),
                         (-.062,s*.097,.099,.037,.05),(.058,s*.079,.099,.042,.042)],wing)
            for j in range(4):
                tone = ('32425d','396195','e3cda5','68604f')[j] if duck else WHITE if j%2 else STONE
                barrel.egg((-.195+j*.011,s*(.107+j*.004),.081+j*.015),(.092,.009,.011),tone,6,-.08)
        neck=Form(name+'Neck',own,(.141,0,.11))
        z=.274 if duck else .446
        if duck:
            neck.loft([(.144,0,.093,.091,.086,UMBER),(.152,0,.179,.048,.057,UMBER),(.15,0,.193,.047,.051,WHITE),
                       (.153,0,.203,.048,.046,WHITE),(.158,0,.224,.047,.049),(.174,0,z,.06,.06)],cap)
        else:
            neck.loft([(.15,0,.098,.071,.077),(.138,0,.201,.047,.048),(.127,0,.288,.033,.04),
                       (.138,0,.386,.036,.038),(.174,0,z,.044,.049)],cap)
        neck.egg((.18,0,z),(.086,.067,.075),cap,10)
        neck.eyes(.204,.059,z+.013,.01)
        neck.loft([(.211,0,z-.013,.033,.031),(.266,0,z-.025,.031,.021),
                   (.32,0,z-.031,.034,.01),(.333,0,z-.033,.016,.01)],'eba432' if duck else 'cd6537',9)
        for s in SIDES:
            neck.egg((.274,s*.017,z-.014),(.007,.003,.003),DUSK,6)
        neck.build()
    else:
        # Layers of short wing coverts and longer tail feathers.
        barrel.loft([(-.232,0,.30,.041,.055),(-.159,0,.247,.091,.109),(-.067,0,.213,.127,.129),
                     (.034,0,.216,.124,.132),(.124,0,.228,.098,.122),(.176,0,.24,.051,.066)],coat,11,.57,cap)
        for i in range(7):
            f=(i-3)/3
            barrel.loft([(-.13,f*.04,.242,.025,.038),(-.193,f*.063,.335,.026,.047),
                 (-.257,f*.083,.415-.057*abs(f),.021,.033),(-.318,f*.089,.422-.069*abs(f),.003,.004)],('314341','303535',DUSK)[i%3],6)
        for s in SIDES:
            barrel.egg((-.059,s*.104,.228),(.136,.034,.092),wing,10,.17)
            for j in range(6):
                tone = [DUSK,UMBER,wing,'95411d','b55c2b','c06b2a'][j]
                barrel.loft([(-.218+.013*j,s*.121,.189+.024*j,.009,.005),
                       (-.081,s*.137,.17+.023*j,.011,.024),(.022,s*.123,.189+.019*j,.009,.014)],tone,6)
            leg=Form(name+('FL' if s<0 else 'FR'),own,(0,s*.048,.18))
            leg.loft([(-.008,s*.066,.217,.044,.042),(-.013,s*.059,.142,.037,.038),
                       (-.036,s*.056,.092,.022,.023)],coat)
            leg.curve([(-.039,s*.056,.124,.013),(-.024,s*.052,.064,.009),(-.01,s*.051,.016,.01)],'de8932')
            for j in range(-1,2):
                leg.curve([(-.036,s*.05,.013,.004),(-.01,s*.05,.014,.008),
                           (.034-abs(j)*.008,s*.05+j*.027,.006,.002)],'de8932',5)
            leg.build()
        neck=Form(name+'Neck',own,(.084,0,.219))
        neck.loft([(.042,0,.194,.077,.081),(.104,0,.231,.096,.095),(.12,0,.312,.074,.079),
                   (.131,0,.391,.051,.051),(.155,0,.424,.059,.052)],cap,11,.47,'e99548')
        for s in SIDES:
            for k in range(5):
                neck.egg((.08+.022*k,.059*s,.32+.006*abs(k-2)),(.064,.01,.013),'e79743' if k%2 else 'c46e32',6,1.2)
        neck.egg((.164,0,.427),(.076,.06,.065),cap,11)
        neck.egg((.191,0,.426),(.05,.06,.042),'ba4622')
        neck.eyes(.193,.058,.436,.011)
        neck.loft([(.212,0,.419,.024,.018),(.25,0,.416,.016,.012),(.268,0,.409,.001,.003)],'f1b54a',8)
        neck.egg((.212,.004,.375),(.016,.022,.033),'bd2924')
        for i in range(5):
            neck.egg((.097+i*.028,0,.484-.005*(i-2)**2),(.025,.015,.041 if i%2 else .032),'c92c23',7,1.1)
        neck.build()
    barrel.build()

def swallow():
    name='Swallow'
    own=species(name)
    body=Form(name+'Trunk',own)
    body.loft([(-.109,0,0,.009,.008),(-.038,0,.003,.026,.023),
              (.042,0,.002,.03,.029),(.093,0,.008,.016,.015)],'eee4c9',7,.2,'28354a')
    body.egg((.074,0,.018),(.036,.026,.025),'232b3a',6)
    body.egg((.071,0,-.006),(.029,.023,.012),'8b3722',6)
    body.curve([(.102,0,.014,.011),(.126,0,.013,.001)],EYE)
    for s in SIDES:
        body.curve([(-.077,0,.003,.013),(-.123,.014*s,.003,.008),(-.182,.036*s,.005,.001)],INK)
        wing=Form(name+('FL' if s<0 else 'FR'),own,(.001,s*.018,.006))
        wing.loft([(-.012,s*.007,.01,.057,.007),(.009,s*.093,.023,.044,.008),
                   (-.042,s*.178,.009,.027,.005),(-.118,s*.236,.0,.002,.001)],'233248',6)
        wing.build()
    body.build()
# length of body, half width and depth, neck root z, muzzle center X/Z, cranium radius,
# muzzle length, ear length, thickness, size, fur base, back, mask and belly.
BREEDS={
    'Ewe': (1.42,.389,.355,.757,1.033,.875,.166,.195,.175,.08,.804,'e9dcc3','fff0cd','55423a','d7bc95'),
    'Goat': (1.24,.242,.293,.76,1.012,1.129,.141,.166,.177,.052,.82,'bd8453','e0b172','81543a','e3c093'),
    'Buck': (1.128,.197,.228,.819,.953,1.331,.108,.169,.15,.049,1.35,'ab5e33','b7754a','89452f','e2bb84'),
    'Sow': (1.882,.374,.382,.67,1.04,.57,.217,.282,.23,.101,.774,'c78371','e5aa89','bd7760','e8af95'),
    'Cow': (1.591,.285,.33,.72,1.018,.826,.154,.206,.159,.068,1.354,'a96a45','be805e','dcc4af','f6e6d5'),
    'Hound': (1.27,.197,.22,.791,.887,1.138,.17,.193,.244,.049,.675,'98613b','c28954','724027','efe0bc'),
    'Cat': (1.623,.258,.293,.732,1.04,1.101,.224,.082,.2,.067,.277,'98542d','db8c51','e49350','f5e2c5'),
    'Hare': (1.665,.359,.36,.695,.997,1.13,.246,.163,.562,.096,.309,'9a7957','b0946c','846649','e9dabc')
}
def paint_coat(body,name,profiles,coat,back,belly,z,d):
    # One continuous shell. Use signed, warped markings in body space, never decals.
    dense=[]
    for a,b in zip(profiles,profiles[1:]):
        steps=max(2,round((b[0]-a[0])/(.026 if name=="Cat" else .034)))
        dense.extend(tuple(u+(v-u)*k/steps for u,v in zip(a,b)) for k in range(steps))
    body.loft(dense+[profiles[-1]],coat,36,.54,back)
    for i,(x,y,h) in enumerate(body.verts):
        t=(h-z)/d
        u=x+.024*sin(7*t+11*y)+.015*sin(14*t-6*y+18*x)
        v=t+.08*sin(x*27+y*5)+.043*sin(58*x+13*y)
        def dye(c,f):
            alpha=max(0,min(1,.5+f))
            body.cols[i]=body.cols[i].lerp(tint(c)*(.73+.22*t),alpha)
        if name=="Cow":
            rear=1-((u+.37-.18*y)/.26)**2-((v-.84)/1.16)**2
            flank=1-((u-.19-.16*y+.043*t)/.157)**2-((v+.38)/.99)**2
            small=1-((u+.094)/.081)**2-((v-.033)/.31)**2
            dye(belly,4*max(rear,flank,small,-v-.87))
        elif name=="Cat":
            dye(UMBER,min(2.3*(cos(36*u+.9*t)-.61),4*(t-.09),10*(.65-abs(x))))
        elif name=="Hound":
            dye('553624',3*(1-((u+.14)/.464)**2-((v-.91)/1.04)**2))
            dye(belly,3*min(u*5-1.8,-v+.11))
        else:
            dye(belly,5*min((-u-.43)*4,.86-abs(v)))

def beast(name):
    own=species(name)
    (length,w,d,z,hx,hz,r,m,ear,a,size,coat,back,mask,belly) = BREEDS[name]
    own.scale=(size,size,size)
    trunk=Form(name+'Trunk',own)
    half=length*.5
    profiles=[(-half,0,z,.31*w,.41*d),(-half*.91,0,z+.012,.69*w,.81*d),
                (-half*.64,0,z+.017,.91*w,d),(-half*.357,0,z+.003,.98*w,.967*d),(-.037,0,z-.031,w,d),
                (half*.31,0,z-.032,.973*w,1.03*d),(half*.666,0,z,.893*w,d*1.04),
                (half*.923,0,z+.018,.768*w,.883*d),(half,0,z+.022,.432*w,.447*d)]
    if name in ('Cow','Cat','Hound','Buck'):
        paint_coat(trunk,name,profiles,coat,back,belly,z,d)
    else:
        trunk.loft(profiles,coat,13,.57,back)
        for s in SIDES:
            trunk.egg((-half*.678,s*w*.536,z-.042),(.317,w*.459,d*1.047),coat,9,.36,back)
            trunk.egg((half*.623,s*w*.521,z),(.251,w*.449,d),coat,9,.36,back)
    if name=='Ewe':
        for j in range(7):
            x=(j-3)*.185
            for q in range(11):
                angle=(q+.25*(j%2))*2*pi/11
                b=(1.0-.055*abs(j-3))*rng.uniform(.96,1.02)
                trunk.egg((x+rng.uniform(-.038,.038),w*b*.777*cos(angle),z+d*b*.763*sin(angle)),
                          (.194,.143,.136),rng.choice(['ece2c9','e7d6b2','d5c6ab','f1e6d2']),6)
    elif name=='Cow':
        trunk.egg((-.337,0,z-d*.9),(.173,.17,.12),'e9b9a0')
        for s in SIDES:
            for side in SIDES:
                trunk.egg((-.338+side*.074,s*.078,z-d-0.088),(.025,.024,.051),'d98b7b')
    trunk.build()
    neck=Form(name+'Neck',own,(half*.62,0,z))
    start=half*.67
    ext=.117 if name=='Buck' else .01
    neck.loft([(start-.122,0,z,.813*w,d*.82),(start,0,z+.025,.858*w,.828*d),
               ((start+hx)*.5-ext,0,(z+hz)*.5+.031,.543*w,.564*d),
               (hx-.073,0,hz-.014,r*.779,r*.856),(hx,0,hz,r*.53,r*.611)],coat,11,.47,back)
    headcoat=mask if name in ['Ewe','Cow','Hare','Hound'] else coat
    neck.egg((hx,0,hz),(1.19*r,.898*r,r),headcoat,12,.317)
    slope= -.09 if name=='Sow' else (-.052 if name in ['Cat','Hare','Hound'] else -.152)
    nose=hx+m+r*.64
    bottom=hz+slope
    radius=r*(.81 if name in ['Sow','Cow'] else .59)
    snout='d38972' if name in ['Cow','Sow'] else ('a25743' if name in ['Cat','Hare'] else '362422')
    neck.loft([(hx,0,hz+.061,.58*r,r*.542),(hx+.463*m,0,hz-.021,.828*r,r*.829),
               (hx+.778*m,0,hz+slope*.59,.881*radius,.643*r),
               (nose-.031,0,bottom,radius*.794,r*.527),(nose,0,bottom-.006,radius*.625,r*.37)],mask,10)
    if name=='Sow':
        neck.egg((nose-.018,0,bottom),(.072,r*.664,r*.558),snout,10)
    else:
        neck.egg((nose-.011,0,bottom+.035),(.219*r,radius*.802,r*.229),snout,9)
    neck.eyes(hx+r*.552,r*.769,hz+r*.146,.156*r if name in ['Hound','Cat','Hare'] else r*.132)
    if name=='Goat':
        neck.loft([(hx+.08,0,hz-.139,.055,.05),(hx+.128,0,hz-.231,.045,.063),
                    (hx+.064,0,hz-.331,.012,.007)],DUSK)
    if name=='Ewe':
        for x in range(5):
            neck.egg((hx-.077+abs(x-2)*.01,(x-2)*.051,hz+.123),(.142,.064,.073),back,7)
    for s in SIDES:
        if name in ['Cow','Sow']:
            p=(nose+(.045 if name=='Sow' else .009),radius*s*.38,bottom+(.012 if name=='Sow' else .041))
            neck.egg(p,(.015,.019,.026),DUSK,7)
        lip=radius*(.61 if name=="Buck" else 1)
        neck.curve([(nose-.019,s*.51*lip,bottom-.041,.006),(nose-.051,s*.73*lip,bottom-.049,.008),
                    (nose-.089,s*.74*lip,bottom-.053,.003)],INK,5)
        if name=='Hound':
            neck.loft([(hx-.032,s*.109,hz+.098,.046,.072),(hx-.074,s*.145,hz+.05,.065,.109),
                       (hx-.092,s*.166,hz-.139,.044,.089),(hx-.062,s*.157,hz-.195,.019,.041)],LEATHER)
        elif name in ['Hare','Cat','Buck']:
            neck.loft([(hx-.048,s*r*.432,hz+r*.574,.069,.054),
                       (hx-.10,s*r*.679,hz+r*.709+ear*.51,ear*.221,ear*.134),
                       (hx-.103,s*r*.996,hz+r*.717+ear,.008,.013)],mask,8)
            neck.egg((hx-.063,s*r*.689,hz+r*.716+ear*.441),
                     (ear*.338,.042,.019),'b4776a',7,1.76)
            if name=='Buck':
                neck.curve([(hx-.058,s*.033,hz+.07,.027),(hx-.107,s*.071,hz+.192,.022),
                           (hx-.141,s*.114,hz+.326,.019),(hx-.141,s*.184,hz+.423,.003)],STONE)
                neck.curve([(hx-.127,s*.114,hz+.293,.021),(hx-.061,s*.106,hz+.373,.003)],STONE)
                neck.curve([(hx-.083,s*.062,hz+.146,.017),(hx-.025,s*.058,hz+.199,.003)],STONE)
        else:
            tilt=-.059 if name=='Ewe' else .079
            neck.loft([(hx-.068,s*r*.597,hz+.073,.053,.046),
                       (hx-.097,s*(r*.597+ear*.62),hz+.09+tilt*.31,.075,.043),
                       (hx-.148,s*(r*.597+ear),hz+.076+tilt,.013,.008)],mask,7)
            if name in ['Goat','Cow']:
                extra=.15 if name=='Goat' else 0
                neck.curve([(hx-.083,s*.066,hz+.094,.041),(hx-.12,s*.117,hz+.193,.028),
                            (hx-.176-extra,s*(.24-extra*.75),hz+.249+extra,.004)],'c0a880',8)
    neck.build()
    tail=Form(name+'Tail',own,(-half*.91,0,z+d*.469))
    if name=='Cow':
        tail.curve([(-.707,0,.942,.037),(-.829,0,.818,.018),(-.857,0,.393,.014)],UMBER)
        tail.egg((-.877,0,.357),(.123,.039,.039),DUSK,7,1.176)
    elif name=='Sow':
        tail.curve([(-.87,0,.809,.033),(-1.028,0,.81,.021),(-1.062,0,.924,.015),
                    (-.988,0,.944,.011),(-.993,0,.892,.008),(-1.097,0,.916,.008)],'c28771')
    elif name in ['Cat','Hound']:
        tail.curve([(-half*.911,0,z+.092,.076),(-half-.172,0,.993,.073),
                    (-half-.227,0,1.283,.054),(-half-.172,0,1.433,.05),(-half-.079,0,1.491,.015)],coat,8)
    else:
        tail.egg((-half,0,z+.044),(.112,.074,.084),belly,8,-.858 if name=='Hare' else .983)
    tail.build()
    for s in SIDES:
        for k in (0,1):
            x=half*(.63 if k==0 else -.647)
            y=w*.542*s
            pivot=(x,y,z)
            legid='FL' if (s,k)==(-1,0) else 'FR' if k==0 else 'HL' if s<0 else 'HR'
            leg=Form(name+legid,own,pivot)
            knee=(x+.009 if k==0 else x-.144,y,z*.424)
            leg.loft([(x,y,z+.023,1.289*a,a*1.652),
                (x-.038 if k==0 else x+.032,y,z*.798,1.673*a,a*(1.887 if k==0 else 2.54)),
                (x-.039 if k==0 else x+.016,y,z*.627,1.135*a,a*1.491),(*knee,.815*a,.951*a)],coat,8)
            shank=Form(name+legid+'Shin',leg.build(),knee)
            x=knee[0]
            low=belly if name in ['Cow','Cat','Hare','Hound'] else mask
            shank.loft([(x,y,knee[2]+.029,a*.513,a*.591),(*knee,a*.868,a*.912),
                        (x+.009,y,.143,a*.634,a*.644),(x+.041,y,.066,a*.741,a*.881)],low,8)
            foot=low if name in ['Hound','Hare','Cat'] else DUSK
            shank.loft([(x+.037,y,.099,a*.742,a*.792),(x+.051,y,.043,.984*a,a*1.251),
                        (x+.067,y,.004,1.13*a,a*1.415)],foot,8)
            shank.build()

horse()
for breed in BREEDS: beast(breed)
fowl('Hen')
fowl('Mallard',duck=True)
fowl('Goose',goose=True)
swallow()
source=PROJECT/'art'/'source'/'blender'/'fauna.blend'
output=PROJECT/'assets'/'animals'/'pastures.glb'
for file in [source,output]: file.parent.mkdir(exist_ok=True,parents=True)
bpy.ops.export_scene.gltf(filepath=str(output),export_format='GLB',export_vertex_color='ACTIVE',
                      export_all_vertex_colors=False,export_cameras=False,export_lights=False,export_animations=False)
for i, root in enumerate(roots.values()):
    root.location = ((i%4)*4,(i//4)*2,0)
for win in bpy.context.screen.areas:
    if win.type=='VIEW_3D':
        win.spaces.active.shading.color_type='VERTEX'
        win.spaces.active.region_3d.view_distance=15
        win.spaces.active.region_3d.view_location=(5,2,0)
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(source),compress=True)
print('Farm models:',len(roots))
