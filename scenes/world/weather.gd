extends Node3D
## Local precipitation. Rebuild neither the emitter nor the particles on a camera cut.
var mode := 0
var particles := true
var wet := 0.0
var drops := CPUParticles3D.new()
var snow := CPUParticles3D.new()
var cover := 0.0

func _ready() -> void:
	for emitter in [drops,snow]:
		add_child(emitter)
		emitter.emitting = false
		emitter.local_coords = false
		emitter.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
		emitter.emission_box_extents = Vector3(14,1,14)
		emitter.direction = Vector3(0.09,-1,0.02)
		emitter.spread = 3.0
		var flake: bool = emitter==snow
		emitter.amount = 650 if flake else 900
		emitter.lifetime = 6.0 if flake else 0.95
		emitter.gravity = Vector3(0.22,-0.1,0)
		emitter.initial_velocity_min = 1.9 if flake else 12.5
		emitter.initial_velocity_max = 2.45 if flake else 16.5
		var material := StandardMaterial3D.new()
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		material.albedo_color = Color("eef6ffbd") if flake else Color("c4d9ec59")
		material.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		var mesh := QuadMesh.new()
		mesh.size = Vector2(.034,.034) if flake else Vector2(.012,.23)
		mesh.material = material
		emitter.mesh = mesh
		emitter.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func cycle(s: Dictionary,eye: Camera3D,v,dt: float) -> void:
	var phase: float = fposmod(s.hour*0.28+s.day*2.47,TAU)
	var natural := smoothstep(0.61,0.93,sin(phase))
	var target: float = [natural,0.0,1.0,0.68][mode]
	cover = move_toward(cover,target,dt*0.74)
	var rain: bool = mode==2 or (mode==0 and s.season!=3)
	var ice: bool = mode==3 or (mode==0 and s.season==3)
	wet = move_toward(wet,cover if rain else 0.0,dt*0.26)
	var active := particles and cover>0.28 and eye.position.y-Land.height(eye.focus)<16
	position = Land.at(eye.focus)+Vector3.UP*9.6
	drops.emitting = active and rain
	snow.emitting = active and ice
	v.atmosphere.set_shader_parameter("overcast",cover)
	v.grove._ink.set_shader_parameter("gust_strength",0.87+cover*0.69)
	v.ground._soil.set_shader_parameter("damp",wet)
	if Craft.pigments: Craft.pigments.set_shader_parameter("damp",wet)
