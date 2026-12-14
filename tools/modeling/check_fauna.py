"""Check solid contact of all independent surfaces in the Blender source."""
import bpy
from mathutils.bvhtree import BVHTree
from mathutils import Vector
from itertools import combinations

def components(obj):
    m=obj.data
    neighbors=[set() for v in m.vertices]
    for e in m.edges:
        a,b=e.vertices
        neighbors[a].add(b)
        neighbors[b].add(a)
    group={}
    parts=[]
    for v in range(len(neighbors)):
        if v in group: continue
        idx=len(parts)
        stack=[v]
        verts=[]
        while stack:
            k=stack.pop()
            if k in group: continue
            group[k]=idx
            verts.append(k)
            stack.extend(neighbors[k])
        parts.append((verts,[]))
    for f in m.polygons: parts[group[f.vertices[0]]][1].append(f)
    return parts

def islands(root):
    shapes=[]
    for obj in root.children_recursive:
        if obj.type!='MESH':continue
        data=obj.data
        matrix=root.matrix_world.inverted() @ obj.matrix_world
        for j,(vs,fs) in enumerate(components(obj)):
            idx={v:i for i,v in enumerate(vs)}
            pts=[matrix @ data.vertices[i].co for i in vs]
            faces=[[idx[i] for i in f.vertices] for f in fs]
            bounds=list(zip(*pts))
            shapes.append((obj.name+str(j),pts,BVHTree.FromPolygons(pts,faces,epsilon=.0001),[(min(a),max(a)) for a in bounds]))
    def inside(p,bvh):
        hit,n,_,dist=bvh.find_nearest(p)
        return dist < .0003 or (p-hit).dot(n)<0
    groups=[{i} for i in range(len(shapes))]
    for i,k in combinations(range(len(shapes)),2):
        if groups[i] is groups[k]:continue
        a,b=shapes[i],shapes[k]
        if any(x[1]+.0003<y[0] or y[1]+.0003<x[0] for x,y in zip(a[3],b[3])):continue
        if a[2].overlap(b[2]) or inside(a[1][0],b[2]) or inside(b[1][0],a[2]):
            both=groups[i]|groups[k]
            for g in both:groups[g]=both
    distinct=sorted(set(map(frozenset,groups)),key=lambda group:-sum(len(shapes[i][1]) for i in group))
    return [[(shapes[i][0],tuple(round(x,3) for x in sum(shapes[i][1],Vector())/len(shapes[i][1]))) for i in group] for group in distinct[1:]]

if __name__=="__main__":
    errors=0
    for root in bpy.context.scene.objects:
        if root.parent or root.type!='EMPTY':continue
        loose=islands(root)
        errors+=len(loose)
        print(root.name,len(loose),str(loose)[:620])
    assert not errors,str(errors)+' detached mesh clusters'
    # One skin per torso. The udder and its four teats remain anatomical parts.
    for name,count in {"Cow":6,"Cat":1,"Hound":1,"Buck":1}.items():
        body=bpy.data.objects[name+"Trunk"]
        assert len(components(body))==count,name+" coat must use vertex paint"
        assert body.data.color_attributes["Colour"].domain=="POINT"
    import sys,json
    from mathutils import Matrix
    if "--" in sys.argv:
        with open(sys.argv[sys.argv.index("--")+1]) as stream:
            poses=json.load(stream)
        axes=Matrix(((1,0,0,0),(0,0,1,0),(0,-1,0,0),(0,0,0,1)))
        for index,frame in enumerate(poses):
            for root in bpy.context.scene.objects:
                if root.parent or root.type!='EMPTY':continue
                for part in root.children_recursive:
                    if part.type!='MESH':continue
                    relative=axes.inverted() @ Matrix(frame[part.name]+[[0,0,0,1]]) @ axes
                    part.matrix_world=root.matrix_world @ relative
            bpy.context.view_layer.update()
            for root in bpy.context.scene.objects:
                if root.parent or root.type!='EMPTY':continue
                loose=islands(root)
                if loose:
                    errors+=len(loose)
                    print("Pose",index,root.name,len(loose),str(loose)[:230])
        print("Poses checked",len(poses),"detached clusters",errors)
        assert not errors
