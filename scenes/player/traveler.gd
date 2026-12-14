class_name Traveler
extends Node3D
## Godot imported skin. Blend poses directly in skeleton local space.
const FOUNDER := preload("res://assets/characters/founder.glb")
const CAST := [
	preload("res://assets/characters/leonor.glb"),preload("res://assets/characters/martim.glb"),
	preload("res://assets/characters/ines.glb"),preload("res://assets/characters/tome.glb"),
	preload("res://assets/characters/beatriz.glb"),preload("res://assets/characters/gil.glb")
]
var rig: Skeleton3D
var joints := {}
var pack: MeshInstance3D
var skin: MeshInstance3D
var fading: ShaderMaterial
var task := "idle"
var jumping := false
const GAIT := preload("res://scenes/player/gait.gd")
var gait := GAIT.new()
var cape := 0.0
var hem := 0.0
var last_pose := Vector2.ZERO
var interval := 0.0
var avoidance := Vector2.ZERO
var breath := 0.0
var effort := 0.0
var laden := 0.0
var body: Node3D
var founder := false
static var bundle: ArrayMesh
static var cloth: ShaderMaterial

func _init(id := -1) -> void:
	founder = id<0
	breath = id*1.86
	gait.phase = fposmod(id*0.317+0.27,1.0) if id>=0 else 0.27
	body = FOUNDER.instantiate() if founder else CAST[id%CAST.size()].instantiate()
	if not founder: body.scale = Vector3.ONE*(0.971+0.039*sin(id*3.76))
	add_child(body)
	rig = body.find_children("*","Skeleton3D",true,false)[0]
	for j in rig.get_bone_count(): joints[rig.get_bone_name(j)] = j
	if not cloth:
		cloth = ShaderMaterial.new()
		cloth.shader = preload("res://shaders/materials/cloth.gdshader")
		cloth.set_shader_parameter("weave",preload("res://assets/characters/weave.png"))
	skin = rig.get_child(0)
	skin.material_override = cloth
	if not bundle:
		var g := Geometry.new()
		g.rock(Vector3.ZERO,Vector3(0.45,0.53,0.34),Color("c39862"))
		g.pole(Vector3.UP*0.278,0.051,0.107,0.128,Color("c2a070"))
		for signum in [-1,1]:
			g.beam(Vector3(signum*0.137,-0.15,0.114),Vector3(signum*0.112,0.155,0.114),0.027,Craft.OAK)
		bundle = g.mesh()
	pack = MeshInstance3D.new()
	pack.mesh = bundle
	pack.visible = false
	body.add_child(pack)

# Keep the simulation and walk phase active while somebody crosses the lens.
# Share the opaque material outside this narrow band.
func frame_visibility(eye: Vector3, focus: Vector3, follow: bool) -> void:
	var delta := position-eye
	var to_hero := focus-eye
	var along := Vector2(to_hero.x,to_hero.z)
	var flat := Vector2(delta.x,delta.z)
	var opacity := 1.0
	if delta.y> -2.52 and delta.y<0.41:
		opacity = smoothstep(0.99,1.58,flat.length())
		if follow and along.length_squared()>1.0:
			var u := flat.dot(along)/along.length_squared()
			if u>0 and u<1.0:
				var offset := flat.distance_to(along*u)
				opacity = minf(opacity,smoothstep(0.35,0.77,offset))
	body.visible = opacity>0.015
	if not body.visible: return
	if opacity>=0.998:
		skin.material_override = cloth
	else:
		if not fading: fading = cloth.duplicate() as ShaderMaterial
		fading.set_shader_parameter("coverage",opacity)
		skin.material_override = fading

func pose(joint: String, x: float, y := 0.0, z := 0.0) -> void:
	rig.set_bone_pose_rotation(joints[joint], Quaternion.from_euler(Vector3(x,y,z)))

func reset_motion(yaw: float) -> void:
	rotation.y = yaw
	gait = GAIT.new()
	cape = 0
	hem = 0
	jumping = false

func walk(velocity: Vector2, dt: float, grounded := true) -> void:
	var pace := velocity.length()
	var yaw_error := 0.0
	if pace>0.045:
		yaw_error = angle_difference(rotation.y,atan2(-velocity.x,-velocity.y))
		rotation.y += clampf(yaw_error*(1.0-exp(-dt*15.5)),-dt*10.3,dt*10.3)
	gait.advance(pace/body.scale.x,dt,jumping,yaw_error)
	var blend := 1.0-exp(-dt*7.5)
	laden = lerpf(laden,float(pack.visible),blend)
	effort = lerpf(effort,float(task in ["work","build"] and pace<0.12),blend)
	breath += dt
	var weight := gait.travel
	var run := gait.running
	var air := gait.in_air
	var cycle := gait.phase*TAU
	var twist := weight*cos(cycle-0.15)
	var inhale := sin(breath*1.71)+0.23*sin(breath*3.24)
	var still := 1.0-maxf(gait.coast,air)
	var balance := (0.76*sin(breath*0.74)+0.24*sin(breath*1.33))*still
	var exert := effort*(0.47-0.45*cos(breath*(4.26 if task=="build" else 2.91)))
	var lean := weight*(0.061+0.164*run)+0.145*air+exert*0.31+0.11*laden
	lean += gait.impact*0.156-0.105*gait.braking+0.022*(gait.coast-weight)
	for i in 2: gait.foot(i,position,basis,body.scale.x,grounded)
	var pelvis := gait.pelvis(balance,exert)
	if dt>0:
		pelvis.y = move_toward(body.position.y,pelvis.y,dt*(1.32 if gait.impact<0.1 else 2.6))
	body.position = pelvis
	var hips := Quaternion.from_euler(Vector3(0.0,0.084*twist+0.032*balance,0.025*weight*sin(cycle)-0.031*balance))
	rig.set_bone_pose_rotation(joints.Hips,hips)
	pose("Spine",-lean-0.011*inhale,-0.19*twist+0.05*exert+gait.turn*0.18,0.044*balance-0.032*weight*sin(cycle)+gait.turn*weight*0.14)
	var look := sin(breath*0.91+1.4)*smoothstep(0.15,0.88,sin(breath*0.57))
	pose("Head",lean*0.61+0.018*cos(breath*1.91)+exert*0.18,still*look*0.32+0.093*twist+0.3*gait.turn,-balance*0.037)
	if founder:
		cape = lerpf(cape,-0.092-0.15*weight-0.32*run-0.18*air+0.09*gait.braking,1.0-exp(-dt*8.0))
		hem = lerpf(hem,cape*0.61-0.044-0.15*gait.coast,1.0-exp(-dt*5.0))
		pose("Satchel",-0.05-0.16*maxf(0.0,-twist)-0.13*run-0.21*air+0.084*gait.braking,0.056*weight*sin(cycle-0.6),-0.053*twist)
		pose("Mantle",cape+0.049*cos(cycle*2.0)*weight,gait.turn*0.27-twist*0.047,0.023*sin(breath*1.84))
		pose("Hem",hem+0.047*sin(breath*2.6)+0.082*weight*cos(cycle*2.0-1.3),-twist*0.065,0.06*gait.turn)
	pack.position = Vector3(0,1.11+0.014*inhale,-0.376-0.08*lean)
	for i in 2:
		gait.solve(rig,joints,hips,body.position,i)
		var side := "L" if i==0 else "R"
		var signum := 1.0 if i==0 else -1.0
		var swing := -signum*cos(cycle-0.32)*weight
		var free := (0.39+0.38*run)*swing-0.142-0.23*run+0.63*lean
		free += 0.036*sin(1.9*breath+signum)*still+0.2*gait.braking+air*signum*0.54
		var spread := 0.026+0.018*inhale+0.102*weight+air*0.51+gait.impact*0.24
		pose("Arm"+side,lerpf(free,0.44,laden)+exert*(0.51+signum*0.24),-signum*(0.062+0.12*run),signum*spread)
		var elbow := 0.23+0.27*weight+1.03*run+0.13*swing+0.38*air+0.49*exert
		pose("Elbow"+side,lerpf(elbow,1.16,laden),-0.13*signum,-signum*(0.28*laden+0.063*weight))
		pose("Hand"+side,-0.067+0.095*swing+0.045*inhale,signum*0.057,-signum*(0.041+0.092*run))
		pose("Fingers"+side,0.0,0.0,-signum*(0.34+0.98*run+0.18*laden+0.051*inhale))
