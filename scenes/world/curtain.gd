extends Craft
## Limestone courses, projecting cornice, a crenellated walk, voussoirs and drums.
const Plan := preload("res://systems/construction/ramparts.gd")
const LIME := Color("988c79")
const CHALK := Color("c2b499")
const SOOT := Color("756b60")
const ASH := Color("776f65")
var draft := false
var rng := RandomNumberGenerator.new()

func tower(p: Vector3,h: float,r: float) -> void:
	var up := Vector3.UP
	pole(p+up*(h-1)*0.5,r,r*0.96,h+1,LIME,20)
	pole(p+up*0.4,r*1.18,r,1.8,ASH,20)
	pole(p+up*(h-0.31),r*0.97,r*1.1,0.63,ASH,20)
	pole(p+up*(h+0.12),r*1.1,r*1.1,0.23,CHALK,20)
	if draft: return
	for y in [1.31,h*0.53,h-0.64]:
		pole(p+up*y,r*1.02,r*1.02,0.14,CHALK,20)
	for i in 20:
		var basis := Basis(up,TAU*i/20)
		var normal := basis.z
		var foot := p+normal*r*0.966
		var pos := foot+up*(h+0.4)
		box(pos,Vector3(r*0.33,0.44,0.48),LIME,basis)
		if i%2==0:
			box(pos+up*0.51,Vector3(r*0.33,0.72,0.44),LIME,basis)
			box(pos+up*0.915,Vector3(r*0.36,0.12,0.52),CHALK,basis)
		if i%4==0:
			var center := foot+up*(h-1.9)+normal*0.025
			box(center,Vector3(0.24,0.86,0.07),SOOT,basis)
			box(center+normal*0.03,Vector3(0.13,0.79,0.06),DARK,basis)
			for d in [-1,1]: box(center+up*(0.46*d),Vector3(0.44,0.14,0.19),CHALK,basis)
		for row in 6:
			var y := 1.6+row*0.65
			if y>h-2.5 or rng.randf()<0.55: continue
			box(foot+up*y,Vector3(r*0.26,0.24,0.07),ASH.lightened(rng.randf()*0.26),basis)
	banner(p+up*(h+0.3),WINE)

func span(a: Vector3,b: Vector3,h: float) -> void:
	var mid := (a+b)*0.5
	var basis := Basis(Vector3.UP,atan2(a.z-b.z,b.x-a.x))
	var width := a.distance_to(b)
	var normal := basis.z
	var up := Vector3.UP
	var ledge := mid+up*h
	box(mid+up*(h-1.1)*0.5,Vector3(width+0.14,h+1.1,1.82),LIME,basis)
	box(ledge,Vector3(width+0.16,0.31,2.22),CHALK,basis)
	if draft: return
	box(mid,Vector3(width+0.16,1.48,2.15),ASH,basis)
	box(mid+up*0.77,Vector3(width+0.16,0.17,2.07),CHALK,basis)
	box(ledge-up*0.35,Vector3(width+0.16,0.39,2.0),ASH,basis)
	for signum in [-1,1]:
		var side: Vector3 = normal*signum
		var rim := ledge+side*0.89
		box(rim+up*0.33,Vector3(width+0.08,0.47,0.4),LIME,basis)
		box(rim+up*0.87,Vector3(width*0.55,0.7,0.4),LIME,basis)
		box(rim+up*1.241,Vector3(width*0.61,0.1,0.49),CHALK,basis)
		box(rim-up*0.44,Vector3(0.34,0.61,0.34),ASH,basis)
		for j in floori((h-1.35)/0.36):
			var tint := LIME.darkened(rng.randf_range(0.09,0.26)) if rng.randf()<0.6 else LIME.lightened(0.1)
			var p := mid+up*(1.03+j*0.36)+basis.x*(0.24 if j%2 else -0.24)
			box(p+side*0.91,Vector3(width*0.53,0.31,0.047),tint,basis)

func entrance(w: Dictionary,h: float) -> void:
	var base := Land.at(Plan.point(w,0.5))
	var basis := Basis(Vector3.UP,atan2(w.a.y-w.b.y,w.b.x-w.a.x))
	var top := base+Vector3.UP*(h+1.75)
	for signum in [-1,1]:
		tower(Land.at(Plan.point(w,0.5+signum*4.25/Plan.length_of(w))),h+2.45,1.91)
		box(base+basis.x*signum*2.54+Vector3.UP*1.08,Vector3(0.61,4.15,2.84),ASH,basis)
	box(top-Vector3.UP*0.39,Vector3(6.45,1.5,2.7),LIME,basis)
	box(top+Vector3.UP*0.4,Vector3(6.48,0.24,2.88),CHALK,basis)
	for i in 5:
		box(top+basis.x*(i-2)+Vector3.UP*0.83,Vector3(0.53,0.65,2.7),LIME,basis)
	var center := base+Vector3.UP*2.43
	for i in 17:
		var a := PI*(i+0.5)/17
		var axis := basis*Basis(Vector3.BACK,a)
		var p := center+axis.x*2.45
		box(p,Vector3(0.46,0.48,2.91),CHALK if i%2 else ASH,axis)
		var gap := top.y-p.y-0.54
		if gap>0: box(p+Vector3.UP*gap*0.5,Vector3(0.5,gap+0.04,2.67),LIME,basis)
	if draft: return
	for s in [-1,1]:
		var seal: Vector3 = top+basis.z*s*1.4
		box(seal-Vector3.UP*0.19,Vector3(0.84,1.16,0.13),WINE,basis)
		box(seal-Vector3.UP*0.19+basis.z*s*0.08,Vector3(0.34,0.34,0.09),GOLD,basis*Basis(Vector3.BACK,PI/4))

func build(w: Dictionary,ghost := false) -> ArrayMesh:
	draft = ghost
	rng.seed = hash(w.a)
	var h: float = Plan.HEIGHTS[w.tier]
	var length := Plan.length_of(w)
	var ends := [[0.0,1.0]]
	if w.type==2:
		ends = [[0.0,0.5-4.25/length],[0.5+4.25/length,1.0]]
		entrance(w,h)
	elif w.type==1:
		tower(Land.at(w.b),h+2.8,2.21)
	for limits in ends:
		var count := maxi(1,roundi((limits[1]-limits[0])*Plan.length_built(w)/1.39))
		var last := Land.at(Plan.point(w,limits[0]))
		for i in count:
			var next := Land.at(Plan.point(w,lerpf(limits[0],limits[1],(i+1.0)/count)))
			span(last,next,h)
			last = next
	return mesh()
