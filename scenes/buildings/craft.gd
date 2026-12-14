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

const DUST := Color("b89566")
const SLATE_BLUE := Color("435257")
const TIN := Color("5c5650")
static var pigments: ShaderMaterial

func mesh() -> ArrayMesh:
	var out := super.mesh()
	if not pigments:
		pigments = ShaderMaterial.new()
		pigments.shader = preload("res://shaders/materials/pigment.gdshader")
		pigments.set_shader_parameter("pigment",preload("res://assets/materials/pigments.png"))
	if out.get_surface_count(): out.surface_set_material(0,pigments)
	return out

func barrel(p: Vector3) -> void:
	# Curved staves, forged bands and a recessed lid.
	for i in 14:
		var a := TAU*i/14
		var axis := Vector3(sin(a),0,cos(a))
		for side in [-1,1]:
			box(p+Vector3.UP*(0.43+0.215*side)+axis*0.329,Vector3(0.145,0.444,0.047),LOG.darkened(0.05*(i%5)),Basis(Vector3.UP,a)*Basis(Vector3.RIGHT,-side*0.118))
	for y in [0.09,0.32,0.59,0.79]:
		pole(p+Vector3.UP*y,0.37-absf(0.43-y)*0.126,0.37-absf(0.43-y)*0.126,0.048,TIN,14)
	pole(p+Vector3.UP*0.829,0.314,0.307,0.041,OAK,14)
	for j in range(-2,3): box(p+Vector3(0,0.85,j*0.1),Vector3(0.59-0.041*j*j,0.018,0.094),LOG.darkened(0.06*(j+2)))

func cloth(p: Vector3,t: float) -> Vector3:
	return p+Vector3(0.54+t*0.49,3.53,sin(t*5)*0.048)

func banner(p: Vector3, col: Color) -> void:
	pole(p+Vector3.UP*2.22,0.068,0.045,4.95,BEAM)
	pole(p+Vector3.UP*4.78,0.107,0,0.32,GOLD)
	box(p+Vector3(0.49,4.53,0),Vector3(1.32,0.07,0.07),LOG)
	for i in 10:
		var x := i*0.2-1
		var l := cloth(p,x)
		var r := cloth(p,x+0.2)
		var edge := col.darkened(0.23) if i==0 or i==9 else col
		edge.a = 0.63
		var a := l-Vector3.UP*(1.35-absf(x)*0.52)
		var b := r-Vector3.UP*(1.35-absf(x+0.2)*0.52)
		quad(l+Vector3.UP*0.98,a,b,r+Vector3.UP*0.98,edge)
		quad(a+Vector3(0,0.08,0.014),a+Vector3.BACK*0.014,b+Vector3.BACK*0.014,b+Vector3(0,0.08,0.014),Color(GOLD,0.63))
		beam(l+Vector3.UP*0.88,l+Vector3.UP*1.04,0.04,OAK)
	var mark := p+Vector3(0.55,-0.11+3.53,0.074)
	for i in [-1,0,1]:
		var stem := mark+Vector3(i*0.18,0.43-absf(i)*0.16,0)
		beam(mark-Vector3.UP*0.38,stem,0.032,Color(GOLD,0.63))
		for j in 3:
			for k in [-1,1]:
				var foot := stem+Vector3.UP*(j*0.092-0.12)
				beam(foot,foot+Vector3(k*0.06,0.1,0),0.045,Color(GOLD,0.63))

func tent(col: Color) -> void:
	var ecru := col.lerp(Color("d2bc8e"),0.51)
	var hem := WINE if col==LINEN else BLUE
	# Pitched linen pavilion. Alternating panels with seams, curved ridge and ropes.
	for i in 32:
		var a := TAU*i/32
		var b := TAU*(i+1)/32
		var left := Vector3(sin(a),0,cos(a))
		var right := Vector3(sin(b),0,cos(b))
		var l := left*(2.11+0.044*cos(i*PI))+Vector3.UP*1.74
		var r := right*(2.11-0.044*cos(i*PI))+Vector3.UP*1.74
		var m := left*0.99+Vector3.UP*2.21
		var n := right*0.99+Vector3.UP*2.21
		var textile := ecru.darkened(0.034*(i%4))
		tri(Vector3.UP*3.04,m,n,textile)
		quad(m,l,r,n,textile)
		if i>=2 and i<30:
			var u := left*2.24-Vector3.UP*0.22
			var v := right*2.24-Vector3.UP*0.22
			var bottom := l.lerp(u,0.77)
			var end := r.lerp(v,0.77)
			quad(l*Vector3(0.97,1,0.97),bottom,end,r*Vector3(0.97,1,0.97),textile.darkened(0.1))
			quad(bottom,u,v,end,textile.darkened(0.23))
			if i%4==2: beam(u,l,0.04,Color("a48a59"))
		if i%4==0: beam(Vector3.UP*3.04,m,0.03,Color("b49a6e"))
		if i%4==0 and i!=0:
			var peg := left*2.68
			beam(peg-Vector3.UP*0.18,peg+Vector3.UP*0.23,0.077,OAK)
			beam(l,peg+Vector3.UP*0.13,0.023,Color("b19261"))
		var tip := (l+r)*0.515-Vector3.UP*(0.31+0.02*cos(i))
		tri(l,tip,r,hem)
		beam(l,r,0.047,GOLD)
	for side in [-1,1]:
		var corner := Vector3(side*0.76,1.71,1.91)
		beam(corner,Vector3(side*0.72,-0.1,2.01),0.094,BEAM)
		tri(corner,Vector3(0,1.74,2.14),Vector3(side*0.68,0.59,2.1),LINEN)
		box(Vector3(0.66*side,0.29,0),Vector3(0.9,0.42,1.9),DUST)
		box(Vector3(0.66*side,0.52,0),Vector3(0.93,0.13,1.5),hem)
	pole(Vector3.UP*3.1,0.07,0.066,0.39,BEAM)
	rock(Vector3.UP*3.24,Vector3(0.2,0.24,0.2),GOLD)
	tri(Vector3.UP*3.22,Vector3.UP*3.01,Vector3(0.75,3.03,0.12),Color(hem,0.31))
	barrel(Vector3(1.56,-0.05,1.9))

func basket(p: Vector3,r: float,c: Color,variant: int) -> void:
	pole(p+Vector3.UP*r*0.44,r*0.76,r,r*0.88,DUST,12)
	for row in 5:
		var ring := r*(0.817+row*0.05)
		pole(p+Vector3.UP*r*(0.14+row*0.187),ring,ring,r*0.093,LOG,12)
	for i in 12:
		var dir := Vector3(sin(i*TAU/12),0,cos(i*TAU/12))
		beam(p+dir*r*0.78,p+(dir*1.028+Vector3.UP*0.88)*r,r*0.068,STRAW)
	for i in 12:
		var size := r*(0.48+i%3*0.046)
		var a := p+Vector3(sin(i*2.4)*sqrt(i)*0.22,1.28-0.033*i,cos(i*2.4)*sqrt(i)*0.22)*r
		rock(a,Vector3(size,size*(0.8 if variant==1 else 1.0),size*(1.52 if variant==1 else 1.0)),c.darkened(i%5*0.056),i*0.55)
		if variant!=1: beam(a,a+Vector3(0.01,size*0.65,0),0.016,BEAM)

func stall(display := true) -> void:
	for x in [-1.86,1.86]:
		for z in [-1.12,1.17]:
			beam(Vector3(x,-0.18,z),Vector3(x*1.015,2.82,z),0.132,OAK)
			beam(Vector3(x,1.76,z),Vector3(x*0.68,2.47,z),0.097,LOG)
			beam(Vector3(x,1.76,z),Vector3(x,2.65,0),0.089,OAK)
			pole(Vector3(x,2.28,z),0.111,0.111,0.128,DUST,9)
		beam(Vector3(x,2.43,1.65),Vector3(x,2.92,0.1),0.088,OAK)
	for z in [-1.13,1.21]: box(Vector3(0,2.46,z),Vector3(4.14,0.115,0.14),OAK)
	for i in 11:
		var col := WINE if i%2==0 else LINEN
		for j in 3:
			var x := (i*3+j)*0.133-2.19
			var l := Vector3(x,2.39-0.043*sin(j*PI/3),1.69)
			var r := Vector3(x+0.133,2.39-0.043*sin((j+1)*PI/3),1.69)
			for side in [-1,1]:
				var q := Vector3(1,1,side)
				var high := Vector3(0,0.55,-1.69)
				var low := Vector3(0,0.14,-0.74)
				quad(l*q,r*q,(r+low)*q,(l+low)*q,col)
				quad((l+low)*q,(r+low)*q,(r+high)*q,(l+high)*q,col)
				var a := l-Vector3.UP*(0.23+0.107*sin(j*PI/3))
				var b := r-Vector3.UP*(0.23+0.107*sin((j+1)*PI/3))
				quad(l*q,a*q,b*q,r*q,col.darkened(0.09))
				beam(a*q,b*q,0.029,DUST)
	box(Vector3(0,0.37,1),Vector3(3.7,0.94,0.86),BEAM)
	for j in 23:
		box(Vector3(j*0.158-1.74,0.38,1.46),Vector3(0.15,0.9,0.076),LOG.darkened(j%4*0.06))
	for y in [0.12,0.74]: box(Vector3(0,y,1.51),Vector3(3.82,0.093,0.1),OAK)
	box(Vector3(0,0.856,1),Vector3(4.0,0.09,1.16),DUST)
	if display:
		for i in 5: basket(Vector3(i*0.734-1.47,0.9,1.12),0.344,[Color("b02c20"),STRAW,Color("87952c"),Color("d37529"),Color("733235")][i],i)
	for i in 5:
		var p := Vector3(1.46-i*0.21,2.49,1.28)
		beam(p,p-Vector3.UP*0.32,0.021,DUST)
		for j in 5:
			rock(p+Vector3(sin(j*4)*0.048,-0.26-j*0.053,cos(j*4)*0.04),Vector3(0.102,0.148,0.111),LINEN)
	barrel(Vector3(-2.13,-0.08,1.32))
	basket(Vector3(-1.44,0.0,1.91),0.43,Color("cf8438"),0)
	basket(Vector3(-0.58,0.0,1.93),0.39,Color("8caa3f"),0)
	barrel(Vector3(2.0,0.0,-0.16))

const TIMBER_HOUSE := preload("res://scenes/buildings/timber.gd")

static func hearth(kind: String, id: int) -> Vector3:
	return TIMBER_HOUSE.new(null,kind,id).hearth()

static func panes(kind: String, id: int) -> PackedVector3Array:
	return TIMBER_HOUSE.new(null,kind,id).panes()

func cottage(kind: String, seed_value: int, stage: int) -> void:
	TIMBER_HOUSE.new(self,kind,seed_value).build(stage)

func stone_ring(rad: float, y: float,h: float, n: int, phase: float) -> void:
	for j in n:
		var a := (j+phase)*TAU/n
		var col := Color("afa081").lerp(Color("6c675f"),0.32+0.31*cos(a*4+y*3))
		box(Vector3(rad*sin(a),y,rad*cos(a)),Vector3(TAU*rad/n*0.982,h*0.949,0.27+0.032*cos(j*4+y)),col,Basis(Vector3.UP,a))

func windmill() -> void:
	pole(Vector3.UP*3.29,2.45,1.57,7.39,Color("cfbfa4"),20)
	for row in 7: stone_ring(2.37-row*0.03,row*0.254-0.2,0.254,23,0.5*(row%2))
	for j in 7:
		var a := j*0.78
		var r := Basis(Vector3.UP,a)
		var p := r*Vector3(0,3.5+cos(j*4)*0.87,2.07+cos(j*4)*-0.11)
		box(p,Vector3(0.56,1.01,0.11),BEAM,r)
		box(p+r.z*0.06,Vector3(0.39,0.86,0.1),Color("303844"),r)
		box(p+r.z*0.13,Vector3(0.06,0.93,0.054),OAK,r)
		box(p+r.z*0.11,Vector3(0.45,0.064,0.11),OAK,r)
		box(p+Vector3.DOWN*0.5,Vector3(0.88,0.13,0.47),SLATE,r)
	for row in 4:
		for i in 29:
			var a := TAU*i/29+0.2*row
			if sin(i*9+row*4)<0.28: continue
			var r := 2.16-row*0.107+0.03*sin(i*8)
			box(Vector3(sin(a)*r,1.88+row*0.9+0.26*sin(i),cos(a)*r),Vector3(0.44,0.22,0.16),Color("ac997c"),Basis(Vector3.UP,a))
	for y in [1.52,5.45,6.68]:
		var r := 2.59-float(y)*0.12
		pole(Vector3.UP*y,r,r,0.195,OAK,20)
	for i in 16:
		var a := TAU*i/16
		var side := Vector3(sin(a),0,cos(a))
		var next := Vector3(sin(a+TAU/16),0,cos(a+TAU/16))
		beam(side*1.93+Vector3.UP*5.5,side*1.73+Vector3.UP*6.68,0.113,OAK)
		beam(next*1.93+Vector3.UP*5.5,side*1.73+Vector3.UP*6.68,0.109,OAK)
	for i in 8:
		var bottom := 2.12-0.253*i
		pole(Vector3.UP*(6.93+i*0.29),bottom,bottom-0.30,0.38,Color("763c27").lightened((i%3)*0.043),20)
	pole(Vector3.UP*9.45,0.1,0.049,1,OAK)
	tri(Vector3.UP*9.91,Vector3.UP*9.56,Vector3(1.61,9.6,0),Color(WINE,0.31))
	rock(Vector3(0,1.84,2.43),Vector3(1.43,1.31,0.26),BEAM)
	box(Vector3(0,0.85,2.42),Vector3(1.43,2.16,0.25),BEAM)
	for i in range(-3,4):
		var h := 2.35-0.054*i*i
		box(Vector3(0.177*i,h*0.5,2.58),Vector3(0.168,h,0.072),LOG.darkened(0.1*(i%3)))
	for h in [0.47,1.51]: box(Vector3(0,h,2.63),Vector3(1.28,0.109,0.065),TIN)
	for i in 11:
		var a := PI*i/10
		box(Vector3(0.82*cos(a),1.79+0.78*sin(a),2.49),Vector3(0.37,0.22,0.27),SLATE.lightened(0.11*(i%3)),Basis(Vector3.BACK,a))
	for i in 5:
		var p := Vector3(-1.41-i%2*0.61,0.37+0.29*(i%2),1.86-i*0.44)
		rock(p,Vector3(0.88,1.1,0.83),DUST.lightened(i*0.07))
		pole(p+Vector3.UP*0.51,0.09,0.21,0.22,LINEN,7)
	barrel(Vector3(1.63,-0.07,2.25))

func crossing() -> void:
	for i in 57:
		var x := i*0.315-8.82
		box(Vector3(x,0.222+0.011*sin(i*3),0),Vector3(0.304,0.25,3.63+0.15*cos(i)),LOG.darkened((i%5)*0.062),Basis(Vector3.UP,0.006*cos(i*7)))
		for z in [-1.33,1.33]: pole(Vector3(x,0.36,z),0.027,0.025,0.032,TIN,6)
	for z in [-1.65,1.65]:
		box(Vector3(0,0.04,z),Vector3(17.9,0.29,0.24),BEAM)
		for i in range(-8,9,2):
			pole(Vector3(i,0,z),0.169,0.117,2.91,OAK)
			pole(Vector3(i,1.5,z),0.194,0.01,0.25,SLATE_BLUE,4)
			for y in [0.47,1.18,1.31]: pole(Vector3(i,y,z),0.145,0.145,0.07,DUST)
			if i==8: continue
			beam(Vector3(i,-0.92,z),Vector3(i+1.21,0.025,z),0.176,OAK)
			beam(Vector3(i,0.47,z),Vector3(i+2,1.21,z),0.088,LOG)
			beam(Vector3(i+2,0.47,z),Vector3(i,1.21,z),0.088,LOG)
			beam(Vector3(i,1.21,z),Vector3(i+2,1.21,z),0.14,OAK)
			beam(Vector3(i,0.47,z),Vector3(i+2,0.47,z),0.109,OAK)

func fountain() -> void:
	for i in 5: stone_ring(0.99,i*0.252-0.092,0.25,13,0.5*(i%2))
	pole(Vector3.UP*0.4,0.93,0.93,0.02,Color("24494e"),18)
	for i in [-1,1]:
		beam(Vector3(i,0,0),Vector3(i,2.73,0),0.16,OAK)
		for j in [-1,1]:
			beam(Vector3(i,1.8,0),Vector3(i,2.4,j*0.69),0.097,LOG)
			beam(Vector3(i,3,0),Vector3(i,2.25,j*1.1),0.119,OAK)
		box(Vector3(0,2.64,i*0.56),Vector3(2.98,0.143,1.43),Color("915136"),Basis(Vector3.RIGHT,i*0.59))
		for j in 15:
			beam(Vector3(-1.41+0.2*j,3.09,0),Vector3(-1.41+0.2*j,2.33,i*1.14),0.069,Color("a55937"))
	beam(Vector3(-1.41,1.87,0),Vector3(1.43,1.87,0),0.131,OAK)
	beam(Vector3(0,0.69,0),Vector3(0,1.85,0),0.034,DUST)
	pole(Vector3.UP*0.75,0.18,0.228,0.35,LOG)

func model(kind: String, id: int, stage := 2) -> ArrayMesh:
	if stage<2 and kind not in ["road","bridge"]:
		cottage(kind,id,stage)
	elif kind=="camp": tent([LINEN,Color("d1ac72"),Color("ca895a")][id%3])
	elif kind=="market": stall(id!=7)
	elif kind=="mill": windmill()
	elif kind=="well": fountain()
	elif kind=="quarry":
		for i in 13: rock(Vector3(sin(i*2.4)*1.8,0.22,cos(i*2.4)*1.8),Vector3(2,1.0+i%3,2.2),SLATE.darkened(0.06*(i%4)),i)
	elif kind=="bridge": crossing()
	elif kind=="road": box(Vector3(0,0,0),Vector3(2.35,0.095,5.1),Color("a58159"))
	else: cottage(kind,id,stage)
	return mesh()

func sails() -> ArrayMesh:
	for i in 4:
		var rot := Basis(Vector3.BACK,PI/2*i)
		box(rot*Vector3(0,2.4,0),Vector3(0.185,4.85,0.17),BEAM,rot)
		for j in 13:
			var h := 1.15+j*0.30
			box(rot*Vector3(0.449,h,0.06),Vector3(1.38,0.048,0.07),LOG,rot)
			if j<12 and j>1:
				var a := Vector3(0.14,h,0.012)
				var b := Vector3(0.95,h,-0.041)
				quad(rot*a,rot*b,rot*(b+Vector3.UP*0.296),rot*(a+Vector3.UP*0.296),LINEN.darkened(j%3*0.025))
		for x in [0.49,1.01]:
			box(rot*Vector3(x,2.94,0.035),Vector3(0.046,3.7,0.064),OAK,rot)
	pole(Vector3.ZERO,0.36,0.26,0.98,BEAM,12,Basis(Vector3.RIGHT,PI/2))
	pole(Vector3.BACK*0.366,0.31,0.31,0.08,TIN,12,Basis(Vector3.RIGHT,PI/2))
	return mesh()
