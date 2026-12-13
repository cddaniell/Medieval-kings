class_name Traveler
extends Node3D

var limbs: Array[Node3D] = []
var body := Node3D.new()
var pack: MeshInstance3D
var phase := 0.0
var blend := 0.0
const FABRICS := [Color("385473"),Color("b16a38"),Color("62754f"),Color("8c4946"),Color("b9a677")]

func _init(id := -1) -> void:
	var hero := id<0
	var tone := FABRICS[0 if hero else id%5] as Color
	var skin := Color("ce9160").darkened((id+1)%4*0.075)
	var g := Geometry.new()
	add_child(body)
	g.pole(Vector3.UP*1.21,0.235,0.279,0.51,tone,9)
	g.pole(Vector3.UP*0.9,0.308,0.227,0.34,tone,9)
	g.pole(Vector3.UP*1.05,0.255,0.254,0.1,Craft.BEAM,10)
	g.box(Vector3(0,1.05,-0.25),Vector3(0.12,0.08,0.04),Craft.GOLD)
	g.rock(Vector3.UP*1.63,Vector3(0.36,0.425,0.37),skin)
	g.rock(Vector3(0,1.71,0.045),Vector3(0.396,0.358,0.389),Craft.BEAM)
	g.box(Vector3(0,1.61,-0.176),Vector3(0.055,0.07,0.063),skin)
	for side in [-1,1]:
		g.box(Vector3(side*0.068,1.655,-0.158),Vector3(0.032,0.022,0.023),Craft.DARK)
	if hero:
		g.pole(Vector3.UP*1.45,0.376,0.204,0.186,Craft.WINE,10)
		g.rock(Vector3(0,1.41,0.18),Vector3(0.49,0.42,0.354),Craft.WINE.darkened(0.2))
		for j in range(-3,4):
			var offset := 0.02*(j%2)
			var rot := Basis(Vector3.RIGHT,-0.21)
			g.box(Vector3(j*0.087,1.0,0.31+offset),Vector3(0.095,0.87,0.045),Craft.WINE.darkened(0.04*abs(j)),rot)
			g.box(Vector3(j*0.087,0.604,0.398+offset),Vector3(0.095,0.036,0.05),Craft.GOLD,rot)
		g.box(Vector3(0,1.04,0.341),Vector3(0.147,0.147,0.033),Craft.GOLD,Basis(Vector3.BACK,PI/4))
		g.box(Vector3(-0.313,0.98,0),Vector3(0.165,0.22,0.23),Craft.LOG)
	elif id%2==0:
		g.pole(Vector3.UP*1.786,0.319,0.14,0.117,Craft.STRAW)
		g.pole(Vector3.UP*1.869,0.159,0.116,0.12,Craft.STRAW)
	else:
		g.rock(Vector3(0,1.756,0.046),Vector3(0.435,0.313,0.45),Craft.LINEN)
	g.spawn(body)
	for side in [-1,1]:
		var leg := Geometry.new()
		leg.pole(Vector3.DOWN*0.29,0.081,0.109,0.58,Color("483832"))
		leg.pole(Vector3.DOWN*0.642,0.082,0.103,0.34,Craft.BEAM)
		leg.box(Vector3(0,-0.795,-0.047),Vector3(0.176,0.151,0.285),Craft.DARK)
		limbs.append(leg.spawn(body,Vector3(side*0.125,0.87,0)))
		var arm := Geometry.new()
		arm.pole(Vector3.DOWN*0.21,0.076,0.119,0.5,tone)
		arm.pole(Vector3.DOWN*0.53,0.061,0.08,0.16,Craft.LOG)
		arm.rock(Vector3.DOWN*0.665,Vector3(0.146,0.2,0.151),skin)
		limbs.append(arm.spawn(body,Vector3(side*0.282,1.407,0)))
	var cargo := Geometry.new()
	cargo.box(Vector3.ZERO,Vector3(0.48,0.46,0.32),Craft.LOG)
	for h in [-0.17,0.17]: cargo.box(Vector3.UP*h,Vector3(0.49,0.06,0.34),Craft.BEAM)
	pack = cargo.spawn(body,Vector3(0,1.2,0.32))
	pack.visible = false

func walk(direction: Vector2, dt: float, run := false) -> void:
	var moving := direction.length_squared()>0.00001
	if moving: rotation.y = lerp_angle(rotation.y,atan2(-direction.x,-direction.y),minf(1,dt*12))
	blend = move_toward(blend,1.0 if moving else 0.0,dt*7)
	phase += dt*(13.0 if run else 8.0)
	body.position.y = absf(sin(phase))*0.062*blend
	for i in 4:
		limbs[i].rotation.x = sin(phase)*blend*(0.77 if run else 0.51)*(1 if i in [0,3] else -1)
