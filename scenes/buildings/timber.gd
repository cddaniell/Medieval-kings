extends RefCounted
## A timber frame is measured from the sill, with its main entrance facing +Z.
## Detail goes directly into the host batch so the house costs a single surface.
const TIMBER := Color("633e28")
const HONEY := Color("a57144")
const OLD := Color("493026")
const BARK := Color("74513a")
const LINEN := Color("f0d5aa")
const IRON := Color("342d29")
const BRASS := Color("e5ae54")
const PANE := Color("303844")
const CLAY := Color("a94f36")
const THATCH := Color("c89550")
const SHINGLE := Color("795139")
const STONE := Color("95877b")
const SILL := Color("51412e")
const CREAM := Color("f8dfa7")
const LEAF := Color("4b6837")
const TRIMS := [Color("4b6b71"),Color("893d35"),Color("546945"),Color("624034"),Color("426750")]

var g: Geometry
var kind: String
var variant: int
var porch := false
var rng := RandomNumberGenerator.new()
var w := 2.27
var d := 2.1
var eaves := 2.81
var pitch := 2.52
var offset := 0.0
var ridge := 0.0
var upper := false
var jetty := 0.0
var door_x := 0.0
var skin := LINEN
var roof := THATCH
var trim := Color("4e6155")
var boards := false
var double_doors := false

func _init(batch: Geometry, project: String, identity: int) -> void:
	g = batch
	kind = project
	variant = identity % 5
	rng.seed = 8746 + 32701 * identity
	trim = TRIMS[variant]
	skin = LINEN.darkened(rng.randf_range(0.0,0.08))
	offset = rng.randf_range(-0.095,0.095)
	match kind:
		"inn","hall","store":
			upper = true
			jetty = 0.26
			w = 2.72 if kind!="store" else 2.46
			d = 2.3 if kind!="store" else 2.15
			eaves = 5.24
			pitch = 2.78
			roof = CLAY if kind!="store" else SHINGLE
			trim = Color("395867") if kind=="inn" else Color("813435")
			boards = kind=="store"
		"house":
			w = [2.37,2.24,2.48,2.39,2.32][variant]
			d = [1.95,2.29,2.03,2.16,2.22][variant]
			pitch = [2.52,2.81,2.24,2.43,2.61][variant]
			eaves = [2.72,2.92,2.85,2.79,2.91][variant]
			door_x = [-0.16,0.29,0.0,0.23,-0.22][variant]
			var family := floori(identity/5.0)
			porch = (variant+family)%3!=0
			trim = TRIMS[(variant+family)%5]
			roof = [THATCH,THATCH,CLAY,SHINGLE,THATCH][(variant+floori(family/5.0))%5]
			skin = [Color("ead3a4"),Color("e0b683"),Color("e6c5a7"),Color("e8cd99"),Color("d5ccae")][variant].darkened(0.035*(family%4))
		"farm":
			w = 2.48
			d = 2.24
			eaves = 2.96
			trim = Color("5e7649")
			door_x = -0.33
		"oven":
			w = 2.33
			d = 1.96
			eaves = 3.06
			pitch = 2.14
			roof = CLAY
			trim = Color("943e31")
			door_x = -0.57
		"barn":
			w = 2.37
			d = 2.27
			eaves = 3.26
			pitch = 2.76
			boards = true
		"wood","saw":
			w = 1.86 if kind=="wood" else 2.29
			d = w-0.13
			roof = SHINGLE
			boards = true
			trim = Color("476356")
			pitch = 2.18
	double_doors = kind in ["store","barn","saw"]
	ridge = eaves+pitch

func hearth() -> Vector3:
	if kind not in ["house","oven","inn","hall","farm"]: return Vector3.ZERO
	var right := -1.0 if kind=="house" and variant in [1,4] else 1.0
	return Vector3(w*0.43*right,ridge+(0.63 if kind=="oven" else 0.36),-d*0.42)

func panes() -> PackedVector3Array:
	var centers := PackedVector3Array()
	if not double_doors:
		if kind!="oven":
			centers.append(Vector3((-w+door_x)*0.52-0.11,1.56,d+0.08))
		centers.append(Vector3((w+door_x)*0.52+0.13,1.56,d+0.08))
	if upper and not boards:
		for side: int in [-1,0,1]:
			if kind=="hall" and side==0: continue
			centers.append(Vector3(side*1.69,3.96,d+jetty+0.08))
	return centers

func stain(c: Color, max_change := 0.11) -> Color:
	var amt := rng.randf_range(-max_change,max_change*0.52)
	return c.lightened(amt) if amt>0 else c.darkened(-amt)

func build(stage: int) -> void:
	plinth()
	if stage<1: return
	frame()
	if stage<2: return
	infill()
	door(Vector3(door_x,0.12,d+0.11),1.01 if not double_doors else 2.31,2.02 if not double_doors else 2.26)
	for p in panes():
		var upstairs := p.y>2
		if p.x>0 and kind=="oven":
			window(p,false,false)
		else:
			var small := w<2.04 or (p.x-door_x)*signf(door_x)>0 and absf(door_x)>0.15
			window(p,not small or upstairs,not boards and (upstairs or p.x*0.5<0.0 or kind=="farm"))
	if upper and not boards: side_windows()
	covering()
	if hearth()!=Vector3.ZERO: chimney(hearth())
	if porch: entry_canopy()
	workyard()

func entry_canopy() -> void:
	var root := Vector3(door_x,2.55,d+0.08)
	var slope := Basis(Vector3.RIGHT,0.29)
	for side in [-1,1]:
		var point := root+Vector3.RIGHT*float(side)*0.56
		g.beam(point-Vector3.UP*0.09,point+slope.z*0.77-Vector3.UP*0.09,0.092,OLD)
		g.beam(point-Vector3.UP*0.51,point+slope.z*0.54-Vector3.UP*0.09,0.071,TIMBER)
	for i in range(-4,5):
		g.box(root+Vector3.RIGHT*i*0.18+slope.z*0.4,Vector3(0.178,0.087,0.86),stain(BARK),slope)
	g.box(root+slope.z*0.82-Vector3.UP*0.052,Vector3(1.69,0.127,0.068),trim,slope)

# A stone projects out of the mortar bed with a sloped, clipped perimeter.
func stone(p: Vector3, size: Vector2, turn: Basis, col: Color) -> void:
	var dx := turn.x*size.x*0.5
	var dy := turn.y*size.y*0.5
	var back := p-turn.z*0.035
	var a := back-dx-dy
	var b := back+dx-dy
	var c := back+dx+dy
	var f := back-dx+dy
	var face := p+turn.z*rng.randf_range(0.026,0.065)
	var lower := face-dy*0.83
	var aa := lower-dx*0.91
	var bb := lower+dx*0.9
	var cc := face+dx*0.94+dy*rng.randf_range(0.74,0.94)
	var ff := face-dx*0.88+dy*rng.randf_range(0.73,0.91)
	g.quad(aa,bb,cc,ff,col)
	g.quad(a,b,bb,aa,col.darkened(0.24))
	g.quad(b,c,cc,bb,col.darkened(0.10))
	g.quad(c,f,ff,cc,col.lightened(0.09))
	g.quad(f,a,aa,ff,col.darkened(0.16))

func masonry(center: Vector3, span: float, rows: int, turn: Basis, h := 0.225) -> void:
	for j in rows:
		var left := -span/2
		while left<span/2-0.002:
			var length := rng.randf_range(0.29,0.63)
			if j%2==0 and left==-span/2: length*=0.54
			if span/2-left-length<0.22: length = span/2-left
			var p := center+turn.x*(left+length/2)+Vector3.UP*((j+0.5)*h)
			stone(p,Vector2(length-0.014,h-0.013),turn,stain(STONE,0.22))
			left += length

func plinth() -> void:
	g.box(Vector3(0,-0.15,0),Vector3(2*w+0.15,1.13,2*d+0.15),Color("61584d"))
	for i in 4:
		var turn := Basis(Vector3.UP,PI*0.5*i)
		var span := w if i%2==0 else d
		var depth := d if i%2==0 else w
		masonry(turn.z*(depth+0.09)-Vector3.UP*0.21,span*2+0.2,3,turn)
		g.box(turn.z*(depth+0.04)+Vector3.UP*0.50,Vector3(2*span+0.27,0.165,0.2),SILL,turn)

func frame() -> void:
	for i in 4:
		var turn := Basis(Vector3.UP,PI*0.5*i)
		var front := i%2==0
		var span := w if front else d
		var depth := d if front else w
		for floor_id in (2 if upper else 1):
			var base := 0.48 if floor_id==0 else 2.74
			var end := 2.63 if floor_id==0 and upper else eaves
			var stretch := jetty if floor_id==1 else 0.0
			var width := span+stretch
			var origin := turn.z*(depth+stretch+0.015)
			for side: int in [-1,1]:
				var x := side*width
				var p := origin+turn.x*x
				g.box(p+Vector3.UP*((base+end)*0.5),Vector3(0.21,end-base+0.16,0.18),stain(TIMBER),turn)
				if not front:
					g.beam(p+Vector3.UP*(end-0.19),origin+turn.x*x*0.17+Vector3.UP*(base+0.15),0.151,stain(TIMBER))
				if not front or floor_id==1:
					g.beam(p+Vector3.UP*(base+0.06),p-turn.x*side*0.68+Vector3.UP*(base+0.63),0.11,TIMBER)
				if front and floor_id==0:
					g.beam(p+Vector3.UP*(end-0.86),p-turn.x*side*0.74+Vector3.UP*(end-0.07),0.118,TIMBER)
			if not front:
				g.box(origin+Vector3.UP*((base+end)*0.5),Vector3(0.17,end-base+0.03,0.19),stain(TIMBER),turn)
			elif floor_id==1:
				for s: int in [-1,1]:
					g.box(origin+turn.x*s*0.84+Vector3.UP*((base+end)*0.5),Vector3(0.13,end-base+0.01,0.16),TIMBER,turn)
			g.box(origin+Vector3.UP*end,Vector3(2*width+0.37,0.206,0.22),stain(TIMBER),turn)
			if upper and floor_id==0:
				for j in range(-4,5):
					var pt := origin+turn.x*(j*span/4.0)
					g.box(pt+Vector3.UP*2.684,Vector3(0.165,0.22,0.84),stain(TIMBER),turn)
					if absi(j)%2==0:
						g.beam(pt+Vector3.UP*2.29,pt+Vector3.UP*2.62+turn.z*0.29,0.115,BARK)
				g.box(origin+turn.z*jetty+Vector3.UP*2.86,Vector3(2*width+0.8,0.155,0.23),TIMBER,turn)
				g.box(origin+turn.z*(jetty+0.11)+Vector3.UP*2.82,Vector3(2*width+0.79,0.038,0.055),HONEY,turn)
	# Paired principal rafters and king post frame both gables.
	for side: int in [-1,1]:
		var z := side*(d+jetty)
		var crown := Vector3(offset,ridge,z)
		for j: int in [-1,1]:
			g.beam(crown,Vector3(j*(w+jetty),eaves,z),0.20,TIMBER)
			g.beam(Vector3(offset,eaves+0.07,z),Vector3(j*(w+jetty)*0.47,eaves+pitch*0.5,z),0.14,TIMBER)
			g.box(Vector3(j*(w+jetty)*0.59,eaves+pitch*0.205,z),Vector3(0.14,pitch*0.41,0.16),TIMBER)
		g.box(Vector3(offset,eaves+pitch*0.5,z),Vector3(0.18,pitch,0.19),TIMBER)
		g.box(Vector3(offset,eaves+pitch*0.55,z),Vector3(w+jetty,0.125,0.15),TIMBER)
	g.box(Vector3(offset,ridge-0.032,0),Vector3(0.17,0.19,(d+jetty)*2+1.19),OLD)

func infill() -> void:
	var ground_y := 2.64 if upper else eaves
	g.box(Vector3(0,ground_y/2+0.1,0),Vector3(2*w,ground_y-0.2,2*d),skin if not boards else OLD)
	if upper:
		g.box(Vector3(0,(2.72+eaves)/2,0),Vector3(2*(w+jetty),eaves-2.72,2*(d+jetty)),skin.lightened(0.08) if not boards else OLD)
	for side: int in [-1,1]:
		var z := side*(d+jetty)
		var x := side*(w+jetty)
		g.tri(Vector3(-x,eaves,z),Vector3(x,eaves,z),Vector3(offset,ridge,z),skin if not boards else BARK)
	for i in 4:
		var turn := Basis(Vector3.UP,PI*0.5*i)
		var span := w if i%2==0 else d
		var depth := d if i%2==0 else w
		if boards:
			var n := ceili(span*8.0)
			for j in n:
				var x := span*(2.0*(j+0.5)/n-1.0)
				var p := turn.z*(depth+0.018)+turn.x*x
				g.box(p+Vector3.UP*(ground_y/2+0.19),Vector3(2.0*span/n-0.009,ground_y-0.38,0.06),stain(HONEY,0.29),turn)
				if upper:
					g.box(p+turn.z*jetty+Vector3.UP*(eaves/2+1.385),Vector3(2.0*(span+jetty)/n-0.013,eaves-2.77,0.054),stain(HONEY,0.29),turn)
		else:
			# Earth render at the foot of the house bears irregular damp marks.
			var origin := turn.z*(depth+0.003)+Vector3.UP*0.583
			var last := 0.075
			for j in 32:
				var a := origin+turn.x*(span*(j/16.0-1.0))
				var b := a+turn.x*span/16.0
				var next := rng.randf_range(0.03,0.26)
				g.quad(a,b,b+Vector3.UP*next,a+Vector3.UP*last,skin.darkened(0.105))
				last = next

func _slope(side: int, t: float, z: float) -> Vector3:
	var fulcrum := w+jetty+0.49
	var curve := -0.085*sin(PI*t)
	var sag := (pow(z/(d+jetty+0.5),2)-0.43)*(0.135 if roof!=THATCH else 0.20)
	var bounce := sin(z*3.1+side)*0.014*t
	return Vector3(lerpf(offset,fulcrum*side,t),ridge-(pitch+0.29)*t+curve+sag+bounce,z)

func _panel(a: Vector3, b: Vector3, c: Vector3, f: Vector3, side: int, col: Color) -> void:
	if side>0: g.quad(a,b,c,f,col)
	else: g.quad(b,a,f,c,col)

func covering() -> void:
	var depth := d+jetty+0.49
	for side: int in [-1,1]:
		var n := Vector3(side*(pitch+0.29),w+jetty+0.49-side*offset,0).normalized()
		for j in 10:
			var z := depth*(j*0.2-1.0)
			var z2 := z+depth*0.2
			for row in 5:
				var t := row*0.2
				_panel(_slope(side,t,z),_slope(side,t,z2),_slope(side,t+0.2,z2),_slope(side,t+0.2,z),side,OLD)
			g.beam(_slope(side,0.99,z)-n*0.032,_slope(side,0.99,z2)-n*0.032,0.124,stain(TIMBER))
			if j>0:
				g.beam(_slope(side,0.69,z)-n*0.1,_slope(side,1.015,z)-n*0.093,0.13,stain(BARK))
		for end: int in [-1,1]:
			var z := (depth-0.047)*end
			for j in 4:
				var a := _slope(side,j*0.25,z)
				var b := _slope(side,j*0.25+0.257,z)
				g.beam(a-n*0.048,b-n*0.048,0.185,stain(TIMBER))
				g.beam(a+n*0.042,b+n*0.042,0.088,stain(HONEY))
			if roof==THATCH:
				g.beam(_slope(side,0.013,z)+n*0.13,_slope(side,1.01,z)+n*0.14,0.09,BARK)
		if roof==THATCH: straw_sheet(side,n,depth)
		else: shingles(side,n,depth)
	ridge_caps(depth)
	if kind in ["inn","hall","store"] or (kind=="house" and variant in [1,2]):
		dormer(1,0.72 if kind=="inn" else 0.38)
	if kind in ["inn","hall"]: dormer(-1,-0.34)

func shingles(side: int, n: Vector3, depth: float) -> void:
	var clay := roof==CLAY
	var rows := ceili((pitch+0.15)*4.9)
	var columns := ceili(depth*7.1)
	for row in rows:
		var t := float(row)/rows
		var a := -depth
		for j in columns+1:
			if a>=depth-0.01: break
			var b := minf(depth,a+depth*(1 if row%2==0 and not j else 2)/columns)
			var z := a+0.006
			var tip := t+(1.12+rng.randf_range(-0.071,0.062))/rows
			var lift := n*rng.randf_range(0.079,0.109)
			var A := _slope(side,t-0.004,z)+n*0.011
			var B := _slope(side,t-0.004,b)+n*0.011
			var C := _slope(side,tip,b)+lift
			var D := _slope(side,tip,z)+lift
			var c := stain(roof,0.225)
			if clay and rng.randf()<0.15: c = c.lerp(HONEY,0.44)
			if clay:
				var E := A.lerp(B,0.5)+n*0.021
				var F := D.lerp(C,0.5)+n*0.023
				_panel(A,E,F,D,side,c)
				_panel(E,B,C,F,side,c.darkened(0.06))
				_panel(D,F,F-n*0.045,D-n*0.045,side,c.darkened(0.40))
				_panel(F,C,C-n*0.045,F-n*0.045,side,c.darkened(0.34))
			else:
				_panel(A,B,C,D,side,c)
				_panel(D,C,C-n*0.038,D-n*0.038,side,c.darkened(0.37))
			if j==0 or b==depth:
				if j==0: _panel(A,D,D-n*0.053,A-n*0.05,side,c.darkened(0.22))
				else: _panel(C,B,B-n*0.05,C-n*0.05,side,c.darkened(0.28))
			a = b

func straw_sheet(side: int, n: Vector3, depth: float) -> void:
	# Overlapping courses of long straw, rounded under at the eaves.
	var columns := ceili(depth*7.5)
	for j in columns:
		var left := depth*(2.0*j/columns-1.0)
		var right := left+2*depth/columns
		var width := right-left
		for row in 5:
			var t := row*0.2-0.02
			var tip := t+rng.randf_range(0.243,0.266)
			var col := stain(THATCH,0.125)
			var h := rng.randf_range(0.249,0.301)
			for k in 4:
				var z := left+k*width/4
				var z2 := z+width/4
				var e := n*(h+sin(PI*0.25*k)*0.026)
				var e2 := n*(h+sin(PI*0.25*(k+1))*0.026)
				var a := _slope(side,t,z)+e*0.49
				var b := _slope(side,t,z2)+e2*0.49
				var c := _slope(side,tip,z2)+e2
				var f := _slope(side,tip,z)+e
				var tint := stain(col,0.10)
				_panel(a,b,c,f,side,tint)
				var overlap := 0.19 if row==4 else 0.34
				var lower_a := f-e*overlap
				var lower_b := c-e2*overlap
				_panel(f,c,lower_b,lower_a,side,tint.darkened(0.2))
				if row==4:
					_panel(lower_a,lower_b,c-e2,f-e,side,tint.darkened(0.37))
					var strand := f.lerp(c,0.44)
					g.tri(f,c,strand+Vector3(side*0.04,-rng.randf_range(0.03,0.126),0),tint)
				if k==0:
					_panel(a,f,f-e,a-e*0.5,side,col.darkened(0.33))
				if k==3:
					_panel(c,b,b-e2*0.5,c-e2,side,col.darkened(0.26))
		var p := _slope(side,0.15,left)+n*0.32
		var q := _slope(side,0.15,right)+n*0.32
		g.beam(p,q,0.047,BARK)
		g.beam(p,_slope(side,0.008,right)+n*0.29,0.036,TIMBER)
		g.beam(q,_slope(side,0.008,left)+n*0.29,0.038,HONEY)

func ridge_caps(depth: float) -> void:
	var count := ceili(depth*4.4)
	var span := (depth+0.11)*2/count
	for i in count:
		var z := -depth-0.11+i*span
		var a := _slope(1,0,z)
		var b := _slope(1,0,z+span)
		if roof==THATCH:
			var rot := Basis(Quaternion(Vector3.UP,(b-a).normalized()))
			g.pole((a+b)*0.5+Vector3.UP*0.107,0.25,0.23,span+0.06,stain(THATCH),8,rot)
			g.pole(a+Vector3.UP*0.107,0.26,0.26,0.035,OLD,8,rot)
		elif roof==CLAY:
			g.pole((a+b)*0.5+Vector3.UP*0.066,0.173,0.15,span+0.045,stain(CLAY),9,Basis(Quaternion(Vector3.UP,(b-a).normalized())))
		else: g.beam(a,b+Vector3.BACK*0.013,0.204,stain(TIMBER))

func dormer(side: int, z: float) -> void:
	var x := (w+jetty)*0.83
	var p := Vector3(x*side,eaves+0.84,z)
	var rot := Basis(Vector3.UP,side*PI/2)
	g.box(p-rot.z*0.67,Vector3(1.08,1.46,1.34),skin,rot)
	var peak := p+Vector3.UP*1.36
	var beam_y := p+Vector3.UP*0.732
	g.tri(beam_y-rot.x*0.54,beam_y+rot.x*0.54,peak,skin)
	g.box(p+Vector3.UP*0.163,Vector3(0.76,0.91,0.069),SILL,rot)
	g.box(p+Vector3.UP*0.14+rot.z*0.047,Vector3(0.58,0.72,0.04),PANE,rot)
	for i in range(-1,2):
		g.box(p+rot.x*i*0.157+Vector3.UP*0.14+rot.z*0.068,Vector3(0.035,0.78,0.055),HONEY,rot)
	g.box(beam_y,Vector3(1.19,0.092,0.143),TIMBER,rot)
	for direction: int in [-1,1]:
		var end := beam_y+rot.x*direction*0.71-Vector3.UP*0.17
		g.box(p+rot.x*0.492*direction,Vector3(0.106,1.39,0.137),TIMBER,rot)
		g.beam(peak+rot.z*0.22,end+rot.z*0.22,0.135,TIMBER)
		g.beam(peak,end,0.14,BARK)
		for i in 4:
			for j in 7:
				var a := peak.lerp(end,i*0.25)+rot.z*(0.253-j*0.295)
				var b := a+(end-peak)*0.297
				var slope := (rot.x*direction+Vector3.UP).normalized()
				var rise := slope*rng.randf_range(0.063,0.081)
				g.quad(a,a-rot.z*0.292,b-rot.z*0.292+rise,b+rise,stain(roof,0.21))
				g.quad(b+rise,b-rot.z*0.292+rise,b-rot.z*0.292,b,roof.darkened(0.34))
		g.quad(peak+rot.z*0.23,peak-rot.z*1.77,end-rot.z*1.77,end+rot.z*0.23,OLD)
	g.beam(peak+rot.z*0.29,peak-rot.z*1.79,0.13,roof.darkened(0.07))

func chimney(top: Vector3) -> void:
	var span := 0.72 if kind=="oven" else 0.56
	var h := 2.16
	var base := top-Vector3.UP*h
	g.box(top-Vector3.UP*(h/2),Vector3(span,h-0.04,span),Color("625447"))
	for i in 4:
		var turn := Basis(Vector3.UP,i*PI/2)
		masonry(base+turn.z*(span/2+0.012),span+0.08,9,turn,0.218)
	g.box(top-Vector3.UP*0.196,Vector3(span+0.15,0.137,span+0.15),STONE.darkened(0.23))
	g.box(top-Vector3.UP*0.096,Vector3(span+0.22,0.13,span+0.22),STONE.lightened(0.09))
	g.box(top-Vector3.UP*0.032,Vector3(span-0.06,0.018,span-0.06),IRON)

func side_windows() -> void:
	for side: int in [-1,1]:
		var turn := Basis(Vector3.UP,side*PI/2)
		for x: float in [-1.16,1.16]:
			# The upper opening is boxed proud of the diagonal tie.
			var center := turn.z*(w+jetty+0.116)+turn.x*x+Vector3.UP*3.97
			g.box(center-turn.z*0.06,Vector3(0.94,1.1,0.19),BARK,turn)
			window(center+turn.z*0.06,false,side>0 and x<0,turn)

func window(center: Vector3, shutters: bool, garden: bool, turn := Basis.IDENTITY) -> void:
	var hor := turn.x
	var out := turn.z
	g.box(center-out*0.086,Vector3(0.93,1.11,0.14),OLD,turn)
	g.box(center-out*0.024,Vector3(0.66,0.82,0.048),PANE,turn)
	for j in [-1,1]:
		g.box(center+hor*j*0.389,Vector3(0.117,1.03,0.119),stain(TIMBER),turn)
		g.box(center+Vector3.UP*j*0.47,Vector3(0.94,0.113,0.135),stain(BARK),turn)
		g.box(center+hor*j*0.346+out*0.038,Vector3(0.037,0.85,0.049),HONEY,turn)
		g.box(center+Vector3.UP*j*0.422+out*0.045,Vector3(0.715,0.033,0.045),HONEY,turn)
		for k in [-1,1]:
			g.box(center+hor*j*0.389+Vector3.UP*k*0.345+out*0.065,Vector3(0.039,0.039,0.024),OLD,turn)
	# Lead came is clipped to each opening. Its lattice reads as diamonds in raking light.
	for diagonal: int in [-1,1]:
		for k in range(-3,4):
			var u := k*0.5
			var left := maxf(-1,-1-u)
			var right := minf(1,1-u)
			var start := center+out*0.009+hor*(left*0.33)+Vector3.UP*(diagonal*(left+u)*0.41)
			var end := center+out*0.009+hor*(right*0.33)+Vector3.UP*(diagonal*(right+u)*0.41)
			var side := hor*0.009
			g.quad(start-side,start+side,end+side,end-side,Color("b58f63"))
	g.box(center+out*0.036,Vector3(0.041,0.85,0.044),TIMBER,turn)
	g.box(center+Vector3.UP*0.128+out*0.035,Vector3(0.71,0.04,0.052),TIMBER,turn)
	g.box(center-Vector3.UP*0.563+out*0.065,Vector3(1.09,0.108,0.317),stain(BARK),turn)
	if shutters:
		for side: int in [-1,1]:
			var hinge := center+hor*side*0.443+out*0.045
			var rotation := turn*Basis(Vector3.UP,-side*rng.randf_range(0.13,0.38))
			var panel := hinge+rotation.x*side*0.164
			for j in range(-1,2):
				g.box(panel+rotation.x*j*0.108,Vector3(0.104,0.944,0.048),stain(trim),rotation)
			for h in [-0.31,0.31]:
				g.box(panel+Vector3.UP*h+rotation.z*0.036,Vector3(0.344,0.068,0.037),trim.darkened(0.19),rotation)
				g.box(panel+Vector3.UP*h+rotation.z*0.057,Vector3(0.302,0.028,0.016),IRON,rotation)
				g.box(panel+Vector3.UP*h+rotation.z*0.065+rotation.x*side*0.117,Vector3(0.03,0.03,0.012),BRASS,rotation)
			g.beam(panel-rotation.x*side*0.117+rotation.z*0.035-Vector3.UP*0.27,panel+rotation.x*side*0.117+rotation.z*0.035+Vector3.UP*0.27,0.045,trim.darkened(0.14))
	if garden: flower_box(center-Vector3.UP*0.52+out*0.22,turn)

func leaf(p: Vector3, end: Vector3, tint: Color) -> void:
	var length := (end-p).length()
	var cross := (end-p).cross(Vector3.UP).normalized()*length*0.27
	var mid := (p+end)*0.5+Vector3.UP*length*0.23
	g.tri(p,mid+cross,end,tint)
	g.tri(p,end,mid-cross,tint.darkened(0.15))

func flower_box(p: Vector3, turn: Basis) -> void:
	var out := turn.z
	var hor := turn.x
	g.box(p,Vector3(1.134,0.219,0.35),BARK,turn)
	g.box(p+Vector3.UP*0.117,Vector3(1.137,0.025,0.348),SILL,turn)
	for h in [-0.071,0.085]:
		g.box(p+Vector3.UP*h+out*0.16,Vector3(1.142,0.029,0.052),HONEY,turn)
	for side: int in [-1,1]:
		var base := p+hor*side*0.396
		g.box(base+out*0.185,Vector3(0.055,0.241,0.037),IRON,turn)
		g.beam(base-out*0.19-Vector3.UP*0.38,base+out*0.08-Vector3.UP*0.11,0.077,TIMBER)
	for k in 22:
		var sprig := p+hor*(k*0.049-0.51)+Vector3.UP*0.115+out*rng.randf_range(-0.1,0.13)
		for j in 6:
			var end := sprig+hor*rng.randf_range(-0.15,0.16)+out*rng.randf_range(-0.06,0.27)+Vector3.UP*rng.randf_range(-0.06,0.16)
			leaf(sprig,end,stain(LEAF,0.22))
		var bloom := sprig+Vector3.UP*rng.randf_range(0.07,0.228)
		var tint := [Color("f7d884"),Color("ebbeb4"),Color("aa2c2f"),Color("fcdfac")][k%4] as Color
		var scale := rng.randf_range(0.031,0.069)
		g.quad(sprig-hor*0.011,sprig+hor*0.011,bloom+hor*0.008,bloom-hor*0.008,LEAF)
		for j in 5:
			var a := j*TAU/5
			var direction := hor*cos(a)+Vector3.UP*sin(a)
			var across := hor*sin(a)-Vector3.UP*cos(a)
			var tip := bloom+direction*scale+out*scale*0.52
			g.tri(bloom,tip-across*scale*0.43,tip+across*scale*0.43,tint)
		g.tri(bloom-hor*0.017,bloom+hor*0.017,bloom+Vector3.UP*0.02+out*0.027,BRASS)

func door(p: Vector3, width: float, h: float) -> void:
	var rise := 0.325 if width<2 else 0.15
	var radius := width*0.5
	var lintel := p+Vector3.UP*(h-rise)
	var n := 9 if width<2 else 14
	g.box(p+Vector3.UP*(h-rise)/2-Vector3.BACK*0.041,Vector3(width+0.23,h-rise,0.16),OLD)
	var tone := stain(HONEY,0.17) if kind!="hall" else trim
	for i in n:
		var x := (i+0.5)*width/n-radius
		var height := h-rise+rise*sqrt(1-pow(x/radius,2))
		var pos := p+Vector3(x,height*0.5,0.035)
		g.box(pos,Vector3(width/n-0.011,height,0.069),stain(tone,0.22))
		var scale := 0.01 if i!=4 else 0.025
		g.tri(pos+Vector3(-0.024,height*0.34,0.036),pos+Vector3(-0.024-scale,-height*0.29,0.036),pos+Vector3(-0.034,height*0.07,0.036),tone.darkened(0.21))
	for side: int in [-1,1]:
		var upright := p+Vector3.RIGHT*side*(radius+0.089)
		g.box(upright+Vector3.UP*(h-rise)/2,Vector3(0.174,h-rise,0.28),stain(TIMBER))
		g.box(upright+Vector3.UP*0.153,Vector3(0.28,0.36,0.29),STONE)
		g.box(upright+Vector3.UP*(h-rise),Vector3(0.25,0.105,0.35),HONEY)
		if side<0 or width>2:
			for y in [0.35,1.43]:
				var block := p+Vector3(side*radius,y,0.088)
				g.box(block-Vector3.RIGHT*side*0.207,Vector3(0.538,0.069,0.037),IRON)
				g.box(block-Vector3.RIGHT*side*0.457,Vector3(0.103,0.103,0.038),IRON,Basis(Vector3.BACK,PI/4))
				for x in [0.056,0.237,0.455]:
					g.box(block-Vector3.RIGHT*side*x+Vector3.BACK*0.022,Vector3(0.028,0.028,0.018),BRASS)
				g.pole(block+Vector3.BACK*0.063,0.033,0.033,0.165,IRON,6)
	if width>2:
		g.box(p+Vector3(0,(h-rise)*0.5,0.104),Vector3(0.089,h-rise,0.105),TIMBER)
		for side: int in [-1,1]:
			g.beam(p+Vector3(0,1.94,0.096),p+Vector3(side*radius,0.2,0.096),0.085,TIMBER)
	for j in 14:
		var a := j*PI/14
		var b := (j+1)*PI/14
		var start := lintel+Vector3(radius*cos(a),rise*sin(a),0.044)
		var end := lintel+Vector3(radius*cos(b),rise*sin(b),0.044)
		g.tri(lintel,start,end,OLD)
		g.beam(start,end,0.187,stain(TIMBER,0.06))
		var key := start.lerp(end,0.5)
		g.box(key+Vector3.BACK*0.093,Vector3(0.038,0.038,0.022),OLD,Basis(Vector3.BACK,-a))
		if kind in ["inn","oven","hall"]:
			var outer_a := lintel+Vector3((radius+0.29)*cos(a),(rise+0.278)*sin(a),0.034)
			var outer_b := lintel+Vector3((radius+0.29)*cos(b),(rise+0.278)*sin(b),0.034)
			g.quad(start,outer_a,outer_b,end,stain(STONE,0.22))
			g.quad(outer_a,outer_a-Vector3.BACK*0.184,outer_b-Vector3.BACK*0.184,outer_b,STONE.darkened(0.14))
	var handle := p+Vector3(0.237,0.913,0.102)
	g.box(handle,Vector3(0.119,0.119,0.044),IRON,Basis(Vector3.BACK,PI/4))
	for i in 8:
		var a := Vector3(cos(i*PI/4),sin(i*PI/4),0)*0.066
		var b := Vector3(cos((i+1)*PI/4),sin((i+1)*PI/4),0)*0.066
		var center := handle+Vector3(0,-0.051,0.035)
		g.beam(center+a,center+b,0.021,BRASS)
	g.box(p+Vector3(0,-0.094,0.27),Vector3(width+0.61,0.213,0.72),STONE.darkened(0.12))
	for j in 4:
		g.box(p+Vector3((j-1.5)*(width+0.86)*0.25,-0.202,0.809),Vector3((width+0.83)*0.25,0.236,0.438),stain(STONE),Basis(Vector3.UP,rng.randf_range(-0.05,0.05)))

func workyard() -> void:
	if kind in ["barn","store"]: wagon(Vector3(-w-0.899,0.0,-0.38))
	if kind=="house" and variant in [0,2,4]: drying_line()
	# Street furniture belongs to the building, including its preview and rotation.
	if kind in ["wood","saw"]:
		for row in 4:
			for i in (5-row):
				var p := Vector3(w+0.22+(i+row*0.5)*0.248,row*0.217+0.12,0)
				g.pole(p,0.129,0.12,d*2.27,stain(OLD,0.2),9,Basis(Vector3.RIGHT,PI/2))
				g.pole(p+Vector3.BACK*d*1.14,0.098,0.1,0.032,stain(HONEY),9,Basis(Vector3.RIGHT,PI/2))
		for i in 3:
			g.box(Vector3(-w-0.4,0.16+i*0.23,0),Vector3(0.7,0.18,3.3),stain(BARK),Basis(Vector3.UP,0.05*i))
		return
	if kind in ["inn","oven","store","hall"]:
		var top := Vector3(-w+0.07,3.23,d+0.12)
		g.beam(top,top+Vector3.BACK*1.56,0.113,OLD)
		g.beam(top-Vector3.UP*0.5,top+Vector3.BACK*0.67,0.09,OLD)
		for t in [0.51,1.26]:
			g.beam(top+Vector3.BACK*t,top+Vector3(0,-0.45,t),0.032,IRON)
		var signboard := top+Vector3(0,-0.81,0.88)
		for j in range(-2,3):
			g.box(signboard+Vector3(0,0.026*absi(j),j*0.217),Vector3(0.116,1.0-0.105*absi(j),0.208),stain(OLD))
		for side: int in [-1,1]:
			for j in range(-1,2):
				var stalk := signboard+Vector3(0.07*side,0.18-absi(j)*0.11,j*0.181)
				g.beam(signboard+Vector3(0.07*side,-0.35,0),stalk,0.027,BRASS)
				for k in range(-1,2):
					for l: int in [-1,1]:
						var base := stalk+Vector3.UP*k*0.063
						g.beam(base,base+Vector3(0,0.073,l*0.049),0.028,BRASS)
	if kind in ["farm","barn"]:
		for j in 7:
			var p := Vector3(w+0.49+sin(j*3.8)*0.18,0.4,0.53*j-1.63)
			g.pole(p,0.403,0.233,1.16,stain(THATCH),10)
			g.pole(p,0.34,0.324,0.094,BARK,10)
			g.pole(p+Vector3.UP*0.662,0.223,0,0.28,stain(THATCH),10)
	if kind in ["house","inn","hall","oven","farm"]:
		var base := Vector3(1.44,0.47,d+0.66)
		for j in 3:
			g.box(base+Vector3.BACK*(j-1)*0.146,Vector3(1.34,0.081,0.136),stain(HONEY))
		for side in [-1,1]:
			g.box(base+Vector3(0.47*side,-0.26,0),Vector3(0.14,0.52,0.38),BARK)
		if kind=="oven":
			for i in 6:
				g.rock(base+Vector3(0.37*(i%3-1),0.13,-0.11+floori(i/3.0)*0.22),Vector3(0.313,0.177,0.221),stain(THATCH))
	if kind in ["house","inn","oven"]:
		g.call("barrel",Vector3(-w+0.21,-0.061,d+0.57))
	if kind=="hall": g.call("banner",Vector3(w+0.21,0,d+0.33),trim)
	if kind=="house":
		for i in 4:
			var stem := Vector3(w+0.48,0.06,-1.61+i*0.81)
			g.beam(stem-Vector3.UP*0.24,stem+Vector3.UP*0.81,0.079,TIMBER)
			if i<3:
				for j in 2: g.beam(stem+Vector3.UP*(0.22+0.42*j),stem+Vector3(0,0.205+0.42*j,0.83),0.073,HONEY)

func silhouette() -> void:
	# Keep the same eaves, frame, pitch, footprint and roof tint in distant views.
	g.box(Vector3(0,eaves*0.5-0.15,0),Vector3(2*w,eaves+0.3,2*d),skin if not boards else BARK)
	for side: int in [-1,1]:
		var peak := Vector3(offset,ridge,d*side)
		var corner := Vector3(w*side,eaves,d)
		g.tri(Vector3(-w,eaves,d*side),Vector3(w,eaves,d*side),peak,skin)
		var a := _slope(side,0.0,-d-0.51)
		var b := _slope(side,0.0,d+0.51)
		var c := _slope(side,1.0,d+0.51)
		var f := _slope(side,1.0,-d-0.51)
		g.quad(a,b,c,f,roof)
		g.beam(a,b,0.198,OLD)
		g.beam(b,c,0.18,OLD)
		g.beam(c,f,0.18,OLD)
		g.beam(a,f,0.18,OLD)
		g.beam(corner,corner-Vector3.UP*eaves,0.19,TIMBER)
		g.box(Vector3(0,2.51,d*side),Vector3(2*w,0.18,0.19),TIMBER)
	for p in panes(): g.box(p,Vector3(0.91,1.1,0.15),PANE)
	g.box(Vector3(door_x,1,d),Vector3(1.2,2.0,0.19),OLD)
	if hearth()!=Vector3.ZERO: g.box(hearth()-Vector3.UP*1.1,Vector3(0.6,2.2,0.6),STONE)

# A parked two-wheel cart. Both wheels and the load share the host surface.
func wagon(center: Vector3) -> void:
	var axle := center+Vector3.UP*0.52
	var turn := Basis(Vector3.FORWARD,PI/2)
	g.pole(axle,0.084,0.084,1.59,OLD,9,turn)
	for s: int in [-1,1]:
		var hub := axle+Vector3.RIGHT*s*0.619
		for i in 16:
			var ray := Vector3(0,cos(i*TAU/16),sin(i*TAU/16))
			var next := Vector3(0,cos((i+1)*TAU/16),sin((i+1)*TAU/16))
			g.beam(hub+ray*0.477,hub+next*0.477,0.088,TIMBER)
			g.beam(hub+ray*0.519,hub+next*0.519,0.032,IRON)
			if i%2==0: g.beam(hub,hub+ray*0.457,0.043,HONEY)
		g.pole(hub,0.121,0.121,0.217,TIMBER,10,turn)
		g.pole(hub+Vector3.RIGHT*s*0.122,0.067,0.067,0.04,IRON,8,turn)
		g.beam(axle+Vector3(0.36*s,0.071,-0.83),axle+Vector3(0.34*s,-0.474,2.27),0.086,BARK)
		for z in [-0.72,0.0,0.72]:
			g.beam(axle+Vector3(s*0.435,0.062,z),axle+Vector3(s*0.531,0.652,z),0.059,OLD)
		for i in 3:
			g.box(axle+Vector3(s*(0.435+i*0.021),0.234+0.147*i,0),Vector3(0.047,0.123,1.64),stain(HONEY),Basis(Vector3.BACK,-s*0.16))
		g.box(axle+Vector3(0,0.334,s*0.795),Vector3(0.89,0.391,0.052),BARK)
	g.box(axle+Vector3.UP*0.117,Vector3(0.9,0.116,1.63),TIMBER)
	for i in 3:
		var bag := axle+Vector3(0,0.438,-0.493+0.48*i)
		g.rock(bag,Vector3(0.695,0.673,0.532),stain(LINEN),0.12*i)
		g.pole(bag+Vector3.UP*0.33,0.064,0.111,0.133,HONEY,7)

func drying_line() -> void:
	var tint := [LINEN,trim,CREAM]
	for signum: int in [-1,1]:
		g.beam(Vector3(-3.16,-0.13,1.34*signum),Vector3(-3.24,1.947,1.34*signum),0.069,BARK)
	for i in 15:
		var z := (i-7.5)*0.179
		var a := Vector3(-3.24,1.733+0.092*z*z,z)
		var b := a+Vector3(0,0.092*(0.358*z+0.032),0.179)
		g.beam(a,b,0.014,OLD)
		if i%5==4: continue
		var j := floori(i/5.0)
		var fall := 0.69+j*0.145
		var c := b+Vector3(0.075*cos((i+1)*1.72),-fall,0)
		var d := a+Vector3(0.075*cos(i*1.72),-fall,0)
		g.quad(a,b,c,d,Color(tint[j],0.77))
		g.quad(c,d,d-Vector3.UP*0.044,c-Vector3.UP*0.044,Color(HONEY,0.77))
