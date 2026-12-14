extends Node3D
const SMOKE := preload("res://shaders/atmosphere/hearth.gdshader")
var hearths := {}
var firelight := OmniLight3D.new()
var phase := 0.0

func _ready() -> void:
	var g := Craft.new()
	var center := Land.at(Vector2(-1.82,10.45))
	for j in 11:
		var a := j*TAU/11
		g.rock(center+Vector3(cos(a)*0.48,0.037,sin(a)*0.48),Vector3(0.29,0.245,0.263),Color("726652").lightened(0.05*(j%4)),a)
	for j in 6:
		var a := j*TAU/6
		g.beam(center+Vector3(cos(a)*0.38,0.058,sin(a)*0.38),center+Vector3(-cos(a)*0.14,0.26,-sin(a)*0.14),0.115,Craft.BEAM)
	g.spawn(self)
	add_child(firelight)
	firelight.position = center+Vector3.UP*0.58
	firelight.light_color = Color("ff994b")
	firelight.omni_range = 4.0
	for j in range(-1,2):
		plume(self,center+Vector3(j*0.13,0.12,0.09*abs(j)),true)
	plume(self,center+Vector3.UP*0.38)

func plume(parent: Node3D,p: Vector3,fire := false) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	var plane := QuadMesh.new()
	plane.size = Vector2(0.53,0.74) if fire else Vector2(2.93,3.85)
	var mat := ShaderMaterial.new()
	mat.shader = SMOKE
	mat.set_shader_parameter("plume",preload("res://assets/environment/clouds.png"))
	mat.set_shader_parameter("fire",fire)
	instance.mesh = plane
	instance.material_override = mat
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	instance.visibility_range_end = 78
	instance.position = p+Vector3.UP*plane.size.y*0.5
	parent.add_child(instance)
	return instance

func connect_hearth(parent: Node3D,b: Dictionary) -> void:
	var p := Craft.hearth(b.kind,b.id)
	if p!=Vector3.ZERO: hearths[b.id] = [plume(parent,p),b]

func update(dt: float,quality: int,daylight: float) -> void:
	phase += dt
	firelight.visible = daylight<0.86 and quality>0
	firelight.light_energy = (1.46+0.18*sin(phase*13.0)+0.09*sin(phase*24))*(1.0-daylight)
	for pair in hearths.values():
		var b: Dictionary = pair[1]
		pair[0].visible = quality>0 and (b.kind!="oven" or b.worker>=0)
