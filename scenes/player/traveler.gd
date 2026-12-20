class_name Traveler
extends Node3D
## Godot imported skin. Blend poses directly in skeleton local space.
const FOUNDER := preload("res://assets/characters/founder.glb")
const CAST := [
	preload("res://assets/characters/leonor.glb"),preload("res://assets/characters/martim.glb"),
	preload("res://assets/characters/ines.glb"),preload("res://assets/characters/tome.glb"),
	preload("res://assets/characters/beatriz.glb"),preload("res://assets/characters/gil.glb")
]
# All eight uniforms bind to the same 23 local bones as the civilian.
static var uniforms := {}
var face_other := 0
var identity := -1
var colours := 0
var civilian: Mesh
var ensign: MeshInstance3D
static var standards := {}
var rig: Skeleton3D
var joints := {}
var pack: MeshInstance3D
var skin: MeshInstance3D
var fading: ShaderMaterial
var task := "idle"
var trade := ""
var goods := ""
var arm_weight := 0.0
static var cargo_meshes := {}
var jumping := false
const GAIT := preload("res://scenes/player/gait.gd")
var gait := GAIT.new()
var cape := 0.0
var hem := 0.0
var last_pose := Vector2.ZERO
var interval := 0.0
var avoidance := Vector2.ZERO
var guard := 0.0
var clash := 0.0
var greeting := 0.0
var express := true
var breath := 0.0
var effort := 0.0
var laden := 0.0
var body: Node3D
var founder := false
static var bundle: ArrayMesh
var crouching := false
var duck := 0.0
var fabric: ShaderMaterial
static var dyes: Array[ShaderMaterial] = []
static var cloth: ShaderMaterial

func _init(id := -1) -> void:
	identity = id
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
		for tone in [Vector3.ONE,Vector3(0.77,0.91,1.08),Vector3(1.06,0.76,0.72),Vector3(0.86,1.02,0.73),Vector3(0.75,0.73,0.83)]:
			var dye := cloth.duplicate() as ShaderMaterial
			dye.set_shader_parameter("tint",tone)
			dyes.append(dye)
	fabric = cloth if founder else dyes[floori(id/float(CAST.size()))%dyes.size()]
	skin = rig.get_child(0)
	civilian = skin.mesh
	skin.material_override = fabric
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
# The standard is worn on the back. Its attachment follows the gait,
# while the cloth shader displaces only the free edge of the pennant.
func standard(leading: bool) -> void:
	if not leading:
		if ensign: ensign.visible = false
		return
	if not ensign:
		ensign = MeshInstance3D.new()
		body.add_child(ensign)
	if not standards.has(colours):
		var g := Craft.new()
		g.pole(Vector3(0,1.13,0),0.029,0.022,2.37,Craft.BEAM)
		g.pole(Vector3.UP*2.32,0.061,0.0,0.19,Craft.GOLD)
		g.beam(Vector3(0,2.2,-0.47),Vector3(0,2.2,0.47),0.047,Craft.OAK)
		for i in 12:
			var a := i/12.0
			var b := (i+1)/12.0
			var col := Craft.GOLD if i in [0,5,6,11] else (Craft.WINE if colours==1 else Color("214798"))
			col.a = 0.67
			var left := Vector3(0.05*sin(a*TAU),2.19,(a-0.5)*0.86)
			var right := Vector3(0.05*sin(b*TAU),2.19,(b-0.5)*0.86)
			g.quad(left,right,right-Vector3.UP*(1.11-0.69*absf(b-0.5)),left-Vector3.UP*(1.11-0.69*absf(a-0.5)),col)
		standards[colours] = g.mesh()
	ensign.mesh = standards[colours]
	ensign.visible = true

func dress(side: int) -> void:
	if founder or colours==side: return
	colours = side
	body.position = Vector3.ZERO
	if not side:
		skin.mesh = civilian
		return
	var name_key := "levy%d"%(identity%6) if side==1 else "guard%d"%(identity%2)
	if not uniforms.has(name_key):
		var outfit: Node3D = load("res://assets/characters/"+name_key+".glb").instantiate()
		var bones: Skeleton3D = outfit.find_children("*","Skeleton3D",true,false)[0]
		var garment: MeshInstance3D = bones.get_child(0)
		assert(garment.skin.get_bind_count()==skin.skin.get_bind_count())
		for index in garment.skin.get_bind_count():
			assert(garment.skin.get_bind_name(index)==skin.skin.get_bind_name(index))
		uniforms[name_key] = garment.mesh
		outfit.free()
	skin.mesh = uniforms[name_key]

func carry(cargo: Dictionary) -> void:
	pack.visible = not cargo.is_empty()
	if not pack.visible: return
	var key: String = cargo.keys()[0] if cargo.size()==1 else "tábuas"
	if key==goods: return
	goods = key
	if not cargo_meshes.has(key):
		var g := Geometry.new()
		match key:
			"floresta","madeira","tábuas":
				for i in 3:
					var p := Vector3(0,i*0.085-0.09,0)
					if key=="tábuas": g.box(p,Vector3(0.72,0.079,0.265),Craft.LOG.lightened(i*0.09))
					else:
						for side in [-1,1]: g.pole(p+Vector3(0,0,side*0.066),0.062,0.059,0.7,Craft.OAK,8,Basis(Vector3.BACK,PI*0.5))
				for side in [-1,1]: g.box(Vector3(0.21*side,0,0),Vector3(0.032,0.29,0.279),Craft.DUST)
			"pão","jazida","pedra":
				g.box(Vector3(0,-0.108,0),Vector3(0.49,0.042,0.34),Craft.LOG)
				for side in [-1,1]:
					g.box(Vector3(0,-0.031,side*0.165),Vector3(0.51,0.14,0.028),Craft.OAK)
					g.box(Vector3(0.238*side,-0.031,0),Vector3(0.028,0.14,0.34),Craft.OAK)
				for i in 3:
					g.rock(Vector3(i*0.141-0.141,0.012,0),Vector3(0.146,0.177,0.274),Color("d09952") if key=="pão" else Color("87887e"),0.04*i)
			"farinha","trigo":
				var col := Color("dbd6bd") if key=="farinha" else Color("b98a50")
				g.rock(Vector3.ZERO,Vector3(0.41,0.48,0.34),col)
				g.pole(Vector3.UP*0.236,0.063,0.093,0.107,col)
				g.pole(Vector3.UP*0.204,0.076,0.075,0.031,Craft.OAK)
			_:
				pack.mesh = bundle
				return
		cargo_meshes[key] = g.mesh()
	pack.mesh = cargo_meshes[key]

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
		skin.material_override = fabric
	else:
		if not fading: fading = fabric.duplicate() as ShaderMaterial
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
	if pace>0.045 or face_other!=0:
		yaw_error = angle_difference(rotation.y,PI*0.5*face_other if face_other!=0 else atan2(-velocity.x,-velocity.y))
		rotation.y += clampf(yaw_error*(1.0-exp(-dt*15.5)),-dt*10.3,dt*10.3)
	gait.advance(pace/body.scale.x,dt,jumping,yaw_error)
	var blend := 1.0-exp(-dt*7.5)
	laden = lerpf(laden,float(pack.visible),blend)
	effort = lerpf(effort,float(task in ["work","build"] and pace<0.12),blend)
	breath += dt
	greeting = maxf(0.0,greeting-dt)
	if express:
		# Close quickly and ease out. Vary the interval and phase between people.
		var period := 3.1+0.74*sin(identity*2.41)
		var tick := fposmod(breath+0.32*sin(breath*0.71),period)
		var blink := smoothstep(0.02,0.09,tick)*(1.0-smoothstep(0.11,0.235,tick))
		rig.set_bone_pose_scale(joints.Lids,Vector3(1.0,1.0-0.94*blink,1.0))
		var brow := rig.get_bone_rest(joints.Brow).origin
		brow.y += 0.0007*sin(breath*1.7)-0.001*blink+0.0024*sin(PI*greeting/1.8)
		rig.set_bone_pose_position(joints.Brow,brow)
	guard = lerpf(guard,float(colours!=0),blend)
	clash = lerpf(clash,float(colours!=0 and face_other!=0),blend)
	var beat := fposmod(breath*(0.58+0.04*sin(identity)),1.0)
	var pull := smoothstep(.04,.33,beat)*(1.0-smoothstep(.33,.46,beat))*clash
	var cut := smoothstep(.33,.49,beat)*(1.0-smoothstep(.49,.86,beat))*clash
	var weight := gait.travel
	var run := gait.running
	var air := gait.in_air
	var cycle := gait.phase*TAU
	var twist := weight*cos(cycle-0.15)
	var inhale := sin(breath*1.71)+0.23*sin(breath*3.24)
	var still := 1.0-maxf(gait.coast,air)
	var balance := (0.76*sin(breath*0.74)+0.24*sin(breath*1.33))*still
	var tempo := 4.26 if task=="build" else float({"oven":3.35,"mill":2.18,"farm":1.96,"saw":4.1,"wood":2.53,"quarry":2.66}.get(trade,2.91))
	var gesture := breath*tempo+0.11*sin(breath*1.5)
	var exert := effort*(0.47-0.45*cos(gesture))
	var knead := effort*float(trade in ["oven","mill"])*sin(gesture)
	var reach := effort*float(trade in ["farm","wood","saw","quarry"])*sin(gesture)
	arm_weight = lerpf(arm_weight,exert,1.0-exp(-dt*12.0))
	duck = lerpf(duck,float(crouching),1.0-exp(-dt*9.0))
	var lean := 0.39*duck+weight*(0.061+0.164*run)+0.145*air+exert*0.31+0.11*laden
	lean += gait.impact*0.156-0.105*gait.braking+0.022*(gait.coast-weight)
	for i in 2: gait.foot(i,position,basis,body.scale.x,grounded)
	lean += 0.11*cut-0.048*pull
	var pelvis := gait.pelvis(balance,exert)
	pelvis.y -= duck*0.245+0.055*clash+0.028*cut
	if dt>0:
		pelvis.y = move_toward(body.position.y,pelvis.y,dt*(1.32 if gait.impact<0.1 else 2.6))
	body.position = pelvis
	var hips := Quaternion.from_euler(Vector3(0.0,0.084*twist+0.032*balance,0.025*weight*sin(cycle)-0.031*balance))
	rig.set_bone_pose_rotation(joints.Hips,hips)
	pose("Spine",-lean-0.011*inhale,0.38*pull-0.31*cut-0.19*twist+0.05*exert+0.178*reach+gait.turn*0.18,0.044*balance-0.032*weight*sin(cycle)+gait.turn*weight*0.14)
	var look := sin(breath*0.91+1.4)*smoothstep(0.15,0.88,sin(breath*0.57))
	pose("Head",0.12*sin(greeting*TAU)*sin(PI*greeting/1.8)+lean*0.61-0.27*effort+0.018*cos(breath*1.91)+exert*0.18,still*look*0.32+0.093*twist+0.3*gait.turn,-balance*0.037)
	if founder:
		cape = lerpf(cape,-0.026-0.038*weight-0.062*run-0.065*air+0.09*gait.braking,1.0-exp(-dt*8.0))
		hem = lerpf(hem,cape*0.33-0.016-0.035*gait.coast,1.0-exp(-dt*5.0))
		pose("Satchel",-0.015-0.058*maxf(0.0,-twist)-0.06*run-0.1*air+0.084*gait.braking,0.056*weight*sin(cycle-0.6),-0.053*twist)
		pose("Mantle",cape+0.019*cos(cycle*2.0)*weight,gait.turn*0.27-twist*0.047,0.023*sin(breath*1.84))
		pose("Hem",hem+0.021*sin(breath*2.6)+0.03*weight*cos(cycle*2.0-1.3),-twist*0.065,0.06*gait.turn)
	if ensign and ensign.visible:
		ensign.position = Vector3(-0.102,1.054,0.191+lean*0.17)
		ensign.rotation = Vector3(0.12+twist*0.027,0.35+0.13*twist,0.022*inhale)
	pack.position = Vector3(0,1.062+0.014*inhale,-0.437-0.08*lean)
	for i in 2:
		gait.solve(rig,joints,hips,body.position,i)
		var side := "L" if i==0 else "R"
		var signum := 1.0 if i==0 else -1.0
		var swing := -signum*cos(cycle-0.32)*weight
		var free := (0.39+0.38*run)*swing-0.142-0.23*run+0.63*lean
		free += 0.036*sin(1.9*breath+signum)*still+0.2*gait.braking+air*signum*0.54
		var spread := 0.026+0.018*inhale+0.102*weight+air*0.51+gait.impact*0.24
		pose("Arm"+side,lerpf(free,0.28,laden)+arm_weight*(0.51+signum*0.24)+0.25*knead+signum*reach*0.42,-signum*(0.062+0.12*run),signum*spread)
		var elbow := 0.23+0.27*weight+1.03*run+0.13*swing+0.38*air+0.49*exert-0.27*knead+0.15*reach
		pose("Elbow"+side,lerpf(elbow,0.95,laden),-0.13*signum,-signum*(0.12*laden+0.063*weight))
		pose("Hand"+side,-0.067+0.095*swing+0.045*inhale,signum*0.057,-signum*(0.041+0.092*run))
		pose("Fingers"+side,0.0,0.0,-signum*(0.34+0.98*run+0.18*laden+0.051*inhale))

		if guard>0.001:
			var left := i==0
			var arm := 0.12+0.39*clash-0.16*cut if left else 0.04+0.17*clash+0.59*pull+0.9*cut
			var bend := 0.73+0.38*clash if left else 0.39+0.54*clash+0.31*pull-0.68*cut
			blend_joint("Arm"+side,Vector3(arm+0.14*swing,0,signum*(0.13+0.12*pull)),guard)
			blend_joint("Elbow"+side,Vector3(bend,0,0),guard)
			blend_joint("Hand"+side,Vector3(-0.63*cut-0.5*guard if not left else -0.1,0.24 if left else 0.0,-1.04 if left else 0.0),guard)
			blend_joint("Fingers"+side,Vector3(0,0,-signum*1.27),guard)

	if not founder and identity%2==0 and colours==0:
		fit_dress()

func fit_dress() -> void:
	# Local to the pelvis. Expand front/back independently with the moving
	# knee and shin envelope, leaving the sides pinned at the belt.
	var near_knee := 0.0
	var far_knee := 0.0
	var near_boot := 0.0
	var far_boot := 0.0
	for i in 2:
		var knee: Vector3 = gait.knees[i]
		var ankle: Vector3 = gait.heels[i]
		var shin := knee.lerp(ankle,0.64)
		near_knee = minf(near_knee,knee.z+0.128)
		far_knee = maxf(far_knee,knee.z-0.11)
		near_boot = minf(near_boot,shin.z+0.065)
		far_boot = maxf(far_boot,shin.z-0.12)
		if ankle.y> -0.66:
			far_knee = maxf(far_knee,ankle.z-0.115)
			far_boot = maxf(far_boot,ankle.z-0.095)
	for key in ["DrapeFront","DrapeBack","EdgeFront","EdgeBack"]:
		var bone: int = joints[key]
		var base := rig.get_bone_rest(bone).origin
		var edge: bool = key.begins_with("Edge")
		var front: bool = key.ends_with("Front")
		base.z += (near_boot if front else far_boot) if edge else (near_knee if front else far_knee)
		base.y += (0.13 if edge else 0.058)*duck
		rig.set_bone_pose_position(bone,base)

func blend_joint(key: String, target: Vector3, amount: float) -> void:
	var id: int = joints[key]
	var source := rig.get_bone_pose_rotation(id)
	rig.set_bone_pose_rotation(id,source.slerp(Quaternion.from_euler(target),amount))
