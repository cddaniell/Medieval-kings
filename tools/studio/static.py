"""Blender 4.3, offline only. Stage licensed static props outside the game for review."""
import argparse
import hashlib
import json
import sys
from pathlib import Path

import bpy
import bmesh
from mathutils import Vector


def export_mesh(obj, target):
    bpy.ops.object.select_all(action='DESELECT')
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj
    bpy.ops.export_scene.gltf(filepath=str(target), use_selection=True,
                              export_format='GLB', export_animations=False)


def convert(row, base, out):
    if row['license'] not in ('CC0-1.0','Kings Medieval') or not row['author'] or not row['source']:
        raise ValueError("Proveniência incompleta")
    src = base / row['file']
    if hashlib.sha256(src.read_bytes()).hexdigest() != row['sha256']:
        raise ValueError(src)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    if src.suffix.lower() == '.obj':
        bpy.ops.wm.obj_import(filepath=str(src))
    elif src.suffix.lower() == '.glb':
        bpy.ops.import_scene.gltf(filepath=str(src))
    else:
        raise ValueError(src.suffix)
    meshes = [o for o in bpy.context.scene.objects if o.type == 'MESH']
    if not meshes or bpy.data.armatures or bpy.data.actions or any(o.data.shape_keys for o in meshes):
        raise ValueError("Apenas malhas estáticas")
    bpy.ops.object.select_all(action='DESELECT')
    for obj in meshes:
        world = obj.matrix_world.copy()
        obj.parent = None
        obj.matrix_world = world
        obj.select_set(True)
    prop = meshes[0]
    bpy.context.view_layer.objects.active = prop
    if len(meshes)>1:
        bpy.ops.object.join()
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    bpy.context.view_layer.update()
    if min(prop.dimensions) <= 0 or row['height_m']<=0:
        raise ValueError('Volume ou altura inválida')
    scale = row['height_m']/prop.dimensions.z
    bm = bmesh.new()
    bm.from_mesh(prop.data)
    bmesh.ops.remove_doubles(bm, verts=list(bm.verts), dist=0.00001/scale)
    bmesh.ops.recalc_face_normals(bm, faces=list(bm.faces))
    pivot = (Vector(prop.bound_box[0])+Vector(prop.bound_box[6]))/2
    pivot.z = min(v.co.z for v in bm.verts)
    for v in bm.verts:
        v.co = (v.co-pivot)*scale
    bm.to_mesh(prop.data)
    bm.free()
    prop.data.update()
    if not prop.data.uv_layers:
        bpy.ops.object.mode_set(mode='EDIT')
        bpy.ops.mesh.select_all(action='SELECT')
        bpy.ops.uv.smart_project(island_margin=.02)
        bpy.ops.object.mode_set(mode='OBJECT')
    bpy.context.view_layer.update()
    bounds = prop.dimensions.copy()
    folder = out / src.stem
    folder.mkdir(parents=True,exist_ok=False)
    export_mesh(prop,folder/'detail.glb')
    if len(prop.data.polygons)>64:
        decimate = prop.modifiers.new('LOD','DECIMATE')
        decimate.ratio = .45
        bpy.ops.object.modifier_apply(modifier=decimate.name)
        export_mesh(prop,folder/'far.glb')
    bpy.ops.mesh.primitive_cube_add(size=1,location=(0,0,bounds.z/2))
    box = bpy.context.object
    box.name = src.stem+'-colonly'
    box.dimensions = bounds
    bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    export_mesh(box,folder/'collision.glb')
    (folder/'record.json').write_text(json.dumps(dict(row,bounds_xyz=list(bounds)),indent=2))


parser = argparse.ArgumentParser()
parser.add_argument('manifest',type=Path)
parser.add_argument('out',type=Path)
args = parser.parse_args(sys.argv[sys.argv.index('--')+1:])
for item in json.loads(args.manifest.read_text()):
    convert(item,args.manifest.parent,args.out)
