class_name Craft
extends Geometry
const OAK := Color("694028")
const LOG := Color("9c643d")
const BEAM := Color("482b20")
const WALL := Color("efd5a4")
const SLATE := Color("777875")
const WINE := Color("a23732")
const LINEN := Color("ffe8bf")
const GOLD := Color("eeb95d")
const DARK := Color("302426")
const STRAW := Color("d4a052")
const BLUE := Color("375b6c")

func barrel(p: Vector3) -> void:
	pole(p+Vector3.UP*0.42,0.35,0.35,0.84,LOG,10)
	for y in [0.1,0.66,0.84]:
		pole(p+Vector3.UP*y,0.365,0.365,0.065,DARK,10)

func banner(p: Vector3, col: Color) -> void:
	beam(p,p+Vector3.UP*4.7,0.095,BEAM)
	pole(p+Vector3.UP*4.78,0.125,0,0.27,GOLD)
	var center := p+Vector3(0.54,3.53,0)
	box(center+Vector3.UP*0.95,Vector3(1.3,0.08,0.08),LOG)
	box(center,Vector3(0.97,1.85,0.05),col)
	tri(center+Vector3(-0.49,-0.9,0),center+Vector3(0,-1.45,0),center+Vector3(0.49,-0.9,0),col)
	for side in [-1,1]:
		box(center+Vector3(side*0.43,0,0),Vector3(0.035,1.8,0.06),GOLD)
		box(center+Vector3(side*0.14,-0.08,0),Vector3(0.085,0.46,0.065),GOLD,Basis(Vector3.BACK,-side*0.6))
	box(center+Vector3.UP*0.18,Vector3(0.24,0.24,0.07),GOLD,Basis(Vector3.BACK,PI/4))

func tent(col: Color) -> void:
	for side in [-1,1]:
		box(Vector3(side*0.95,1,0),Vector3(2.93,0.085,4.1),col,Basis(Vector3.BACK,-side*0.85))
		beam(Vector3(0,2.15,2),Vector3(side*2,-0.15,2),0.095,OAK)
		tri(Vector3(0,2.1,1.96),Vector3(side*1.9,-0.1,1.96),Vector3(side*0.57,-0.1,1.96),col.darkened(0.15))
	tri(Vector3(-1.95,-0.1,-2),Vector3(1.95,-0.1,-2),Vector3(0,2.15,-2),col)
	box(Vector3(0,2.1,0),Vector3(0.13,0.13,4.6),OAK)
	barrel(Vector3(1.54,0,2.36))

func stall() -> void:
	for x in [-1.8,1.8]:
		for z in [-1.1,1.1]: box(Vector3(x,1.25,z),Vector3(0.12,2.75,0.12),OAK)
	for i in 9:
		var x := (i-4)*0.49
		var col := WINE if i%2==0 else LINEN
		box(Vector3(x,2.5,0),Vector3(0.49,0.08,3.4),col,Basis(Vector3.RIGHT,0.21))
		box(Vector3(x,2.0,1.64),Vector3(0.49,0.36,0.09),col)
		tri(Vector3(x-0.245,1.83,1.64),Vector3(x,1.63,1.64),Vector3(x+0.245,1.83,1.64),col)
	box(Vector3(0,0.4,1),Vector3(3.7,1.0,0.86),OAK)
	for y in [0.15,0.78]: box(Vector3(0,y,1.45),Vector3(3.8,0.12,0.1),LOG)
	for i in 30:
		rock(Vector3(i%10*0.34-1.55,0.96,0.7+floori(i/10.0)*0.3),Vector3(0.31,0.29,0.3),[GOLD,WINE,Color("94ae47")][i%3])
	barrel(Vector3(-2.34,0,1))
	banner(Vector3(2.18,0,1.17),WINE)

func window(p: Vector3, col: Color) -> void:
	box(p,Vector3(0.83,1.08,0.11),BEAM)
	box(p+Vector3.BACK*0.05,Vector3(0.67,0.9,0.1),DARK)
	box(p+Vector3.BACK*0.1,Vector3(0.05,1.0,0.11),OAK)
	box(p+Vector3.BACK*0.1,Vector3(0.74,0.06,0.11),OAK)
	for side in [-1,1]:
		box(p+Vector3.RIGHT*side*0.61,Vector3(0.35,0.99,0.08),col)
	box(p+Vector3(0,-0.54,0.08),Vector3(1.62,0.1,0.25),LOG)

func hanging_sign(x: float,z: float) -> void:
	box(Vector3(x,2.94,z+0.77),Vector3(0.105,0.15,1.76),OAK)
	for offset in [0.55,1.21]:
		box(Vector3(x,2.6,z+offset),Vector3(0.04,0.6,0.04),DARK)
	box(Vector3(x,2.28,z+0.88),Vector3(0.14,0.72,1.03),BEAM)
	box(Vector3(x,2.28,z+0.88),Vector3(0.16,0.62,0.94),WINE)
	for i in [-1,0,1]:
		box(Vector3(x,2.28,z+0.88+i*0.19),Vector3(0.18,0.23 if i else 0.37,0.09),GOLD,Basis(Vector3.RIGHT,-i*0.36))

func cottage(kind: String, seed_value: int, stage: int) -> void:
	var tall := kind in ["inn","hall","store"]
	var half := 2.65 if tall else (1.86 if kind=="wood" else 2.23)
	var depth := half-0.15
	var y := 5.0 if tall else 2.68
	var roof := Color("ad5031") if tall or kind=="oven" else STRAW
	var trim := [BLUE,WINE,Color("516546")][seed_value%3] as Color
	var plaster := LOG if kind in ["barn","wood","saw"] else WALL.darkened(0.04*(seed_value%4))
	box(Vector3(0,-0.22,0),Vector3(2*half+0.24,1.0,2*depth+0.2),SLATE)
	if stage<1: return
	for x in [-half,half,0.0]:
		for z in [-depth,depth]:
			box(Vector3(x,y/2,z),Vector3(0.2,y,0.2),BEAM)
	for h in [0.4,2.54,y]:
		for side in [-1,1]:
			box(Vector3(0,h,side*depth),Vector3(2*half+0.3,0.18,0.16),OAK)
			box(Vector3(side*half,h,0),Vector3(0.17,0.18,2*depth+0.2),BEAM)
	if stage<2: return
	box(Vector3(0,y/2,0),Vector3(half*2-0.04,y,depth*2-0.04),plaster)
	for side in [-1,1]:
		tri(Vector3(-half,y,side*depth),Vector3(half,y,side*depth),Vector3(0,y+2.4,side*depth),plaster)
		for j in range(-2,3):
			var h := 2.45-absf(j*0.77)*2.4/half
			box(Vector3(j*0.77,y+h*0.5,side*depth),Vector3(0.12,h,0.14),OAK)
		var a := atan2(2.48,half)
		var length := half/cos(a)+0.73
		for j in 7:
			var dist := length*(j+0.5)/7
			box(Vector3(side*dist*cos(a),y+2.48-dist*sin(a),0),Vector3(length/7+0.09,0.24,depth*2+0.94),roof.darkened(0.025*((j+seed_value)%3)),Basis(Vector3.BACK,-side*a))
		for z in [-depth-0.46,depth+0.46]:
			beam(Vector3(0,y+2.56,z),Vector3(side*(half+0.55),y-0.42,z),0.17,BEAM)
		for h in ([0.48,2.6] if tall else [0.48]):
			for z in [-depth,0.0]:
				beam(Vector3(half*side,h,z),Vector3(half*side,h+1.86,z+depth),0.13,OAK)
				box(Vector3(side*half,h+1,z),Vector3(0.15,2,0.16),BEAM)
		window(Vector3(side*half*0.63,1.52,depth),trim)
		if tall:
			window(Vector3(side*half*0.58,3.72,depth),trim)
			beam(Vector3(side*half,2.6,depth),Vector3(side*0.1,4.94,depth),0.14,BEAM)
	box(Vector3(0,y+2.51,0),Vector3(0.22,0.2,depth*2+1.06),OAK)
	box(Vector3(0,1.13,depth+0.1),Vector3(1.26,2.22,0.21),BEAM)
	for i in 5: box(Vector3((i-2)*0.21,1.06,depth+0.22),Vector3(0.2,2.02,0.08),LOG)
	for h in [0.58,1.61]: box(Vector3(0,h,depth+0.28),Vector3(1.05,0.12,0.07),OAK)
	box(Vector3(0,0.04,depth+0.38),Vector3(1.65,0.26,0.6),SLATE)
	if kind in ["house","oven","inn","hall"]:
		box(Vector3(1,y+1.7,-0.8),Vector3(0.62,2.83,0.58),SLATE)
		box(Vector3(1,y+3.08,-0.8),Vector3(0.78,0.18,0.75),BEAM)
	if kind=="inn":
		hanging_sign(-half+0.18,depth)
		for side in [-1,1]:
			var center := Vector3(side*half*0.58,3.03,depth+0.19)
			box(center,Vector3(1.51,0.24,0.3),LOG)
			for i in 7:
				var sprig := center+Vector3(i*0.2-0.61,0.16,0.02)
				rock(sprig,Vector3(0.33,0.36,0.38),Color("446233"))
				rock(sprig+Vector3(0.05,0.12,0.09),Vector3.ONE*0.13,GOLD if i%2==0 else WINE)
	if kind=="farm":
		for i in 3:
			pole(Vector3(-2.92,i*0.36+0.21,1-i*0.53),0.54,0.48,0.69,STRAW,9)
			pole(Vector3(-2.92,i*0.36+0.21,1-i*0.53),0.54,0.54,0.06,LOG,9)
	if tall:
		banner(Vector3(half+0.34,0,depth+0.43),trim)
	else:
		barrel(Vector3(half-0.5,0,depth+0.65))
	if kind in ["wood","saw"]:
		for i in 7:
			pole(Vector3(-half-0.36,0.2+i%3*0.32,(i%2)*0.6),0.19,0.19,2.7,LOG,7,Basis(Vector3.RIGHT,PI/2))

func model(kind: String, id: int, stage := 2) -> ArrayMesh:
	if stage<2 and kind not in ["road","bridge"]:
		cottage(kind,id,stage)
	elif kind=="camp": tent([LINEN,Color("d1ac72"),Color("ca895a")][id%3])
	elif kind=="market": stall()
	elif kind=="mill":
		pole(Vector3(0,3.25,0),2.5,1.56,7.5,WALL,12)
		for h in [0.48,3.5,6.6]: pole(Vector3.UP*h,2.58-h*0.12,2.57-h*0.12,0.22,OAK,12)
		pole(Vector3.UP*8,2.15,0,2.74,WINE,12)
		box(Vector3(0,1,2.4),Vector3(1.25,2.3,0.21),BEAM)
	elif kind=="well":
		pole(Vector3.UP*0.35,1.16,1.16,1.3,SLATE,12)
		pole(Vector3.UP*1.01,0.92,0.92,0.03,DARK,12)
		for i in [-1,1]: beam(Vector3(i,0,0),Vector3(i,2.6,0),0.16,OAK)
		pole(Vector3.UP*2.85,1.95,0,1.25,STRAW,4,Basis(Vector3.UP,PI/4))
	elif kind=="quarry":
		for i in 13: rock(Vector3(sin(i*2.4)*1.8,0.22,cos(i*2.4)*1.8),Vector3(2,1.0+i%3,2.2),SLATE.darkened(0.06*(i%4)),i)
	elif kind=="bridge":
		for i in 45: box(Vector3(i*0.4-8.8,0.23,0),Vector3(0.39,0.25,3.5),LOG.darkened((i%3)*0.06))
		for z in [-1.65,1.65]:
			for i in range(-8,9,2): box(Vector3(i,0,z),Vector3(0.21,2.8,0.21),BEAM)
			box(Vector3(0,1.22,z),Vector3(17.9,0.16,0.16),OAK)
	elif kind=="road": box(Vector3(0,0,0),Vector3(2.35,0.095,5.1),Color("a58159"))
	else: cottage(kind,id,stage)
	return mesh()

func sails() -> ArrayMesh:
	for i in 4:
		var rot := Basis(Vector3.BACK,PI/2*i)
		box(rot*Vector3(0,2.4,0),Vector3(0.19,4.85,0.17),BEAM,rot)
		box(rot*Vector3(0.58,3.05,0),Vector3(1.0,3.45,0.09),LINEN,rot)
		for j in 7:
			box(rot*Vector3(0.58,1.35+j*0.55,0.05),Vector3(1.16,0.06,0.08),LOG,rot)
	rock(Vector3.ZERO,Vector3.ONE*0.75,LOG)
	return mesh()
