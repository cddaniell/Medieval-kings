class_name Geometry
extends RefCounted
## Batch static coloured parts into one surface, with hard edges.
var points := PackedVector3Array()
var normals := PackedVector3Array()
var colours := PackedColorArray()
static var material: StandardMaterial3D
static var shapes := {}

func tri(a: Vector3, b: Vector3, c: Vector3, colour: Color) -> void:
	var n := (b-a).cross(c-a).normalized()
	points.append(a)
	points.append(c)
	points.append(b)
	for i in 3:
		normals.append(n)
		colours.append(colour)

func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, colour: Color) -> void:
	tri(a,b,c,colour)
	tri(a,c,d,colour)

func part(key: String, pos: Vector3, size: Vector3, colour: Color, rotation := Basis.IDENTITY) -> void:
	var source: Array = shapes[key]
	var verts: PackedVector3Array = source[0]
	var norms: PackedVector3Array = source[1]
	for i in verts.size():
		points.append(rotation*(verts[i]*size)+pos)
		normals.append(rotation*(norms[i]/size).normalized())
		colours.append(colour)

func box(p: Vector3, s: Vector3, col: Color, rot := Basis.IDENTITY) -> void:
	if not shapes.has("box"):
		cache("box",BoxMesh.new())
	part("box",p,s,col,rot)

func pole(p: Vector3, bottom: float, top: float, h: float, col: Color, sides := 8, rot := Basis.IDENTITY) -> void:
	var ratio := snappedf(top/bottom,0.02)
	var key := "%s/%s"%[sides,ratio]
	if not shapes.has(key):
		var cyl := CylinderMesh.new()
		cyl.radial_segments = sides
		cyl.rings = 0
		cyl.bottom_radius = 1
		cyl.top_radius = ratio
		cyl.height = 1
		cache(key,cyl)
	part(key,p,Vector3(bottom,h,bottom),col,rot)

func beam(a: Vector3, b: Vector3, width: float, col: Color) -> void:
	box((a+b)*0.5, Vector3(width,a.distance_to(b),width),col,Basis(Quaternion(Vector3.UP,(b-a).normalized())))

func rock(p: Vector3, s: Vector3, col: Color, yaw := 0.0) -> void:
	if not shapes.has("rock"):
		var shell := SphereMesh.new()
		shell.radial_segments = 7
		shell.rings = 3
		cache("rock",shell,true)
	part("rock",p,s,col,Basis(Vector3.UP,yaw))

static func cache(key: String, mesh: PrimitiveMesh, flat := false) -> void:
	var arrays := mesh.get_mesh_arrays()
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	for i in arrays[Mesh.ARRAY_INDEX]:
		v.append(arrays[Mesh.ARRAY_VERTEX][i])
		n.append(arrays[Mesh.ARRAY_NORMAL][i])
	if flat:
		for i in range(0,v.size(),3):
			var normal := (v[i+2]-v[i]).cross(v[i+1]-v[i]).normalized()
			for j in 3: n[i+j] = normal
	shapes[key] = [v,n]

func mesh() -> ArrayMesh:
	if not material:
		material = StandardMaterial3D.new()
		material.vertex_color_use_as_albedo = true
		material.roughness = 0.96
		material.cull_mode = BaseMaterial3D.CULL_DISABLED
	var out := ArrayMesh.new()
	if points.is_empty(): return out
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = colours
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	out.surface_set_material(0,material)
	return out

func spawn(parent: Node3D, pos := Vector3.ZERO) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh()
	parent.add_child(node)
	node.position = pos
	return node
