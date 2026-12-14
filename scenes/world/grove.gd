extends RefCounted
## Atlas coordinates refer to the original procedurally painted PNG.
## Each species uses a single mesh surface and shares the same wind material.
const BARK := Rect2(3,515,250,506)
const SILVER := Rect2(259,515,250,506)
const LEAF := Rect2(2,2,508,508)
const FIR := Rect2(514,2,508,508)
const BLADE := Rect2(514,514,252,252)
const SPIKE := Rect2(770,514,252,252)
const STRAW := Rect2(514,770,252,252)
const CATKIN := Rect2(770,770,252,252)
const OAK := 0
const BIRCH := 1
const BEECH := 2
const WILLOW := 3
const SPRUCE := 4
const GOLDEN_ANGLE := 2.39996323
const HEIGHT := [8.15,9.4,8.35,7.2,10.7]
const SPREAD := [3.65,2.48,3.18,3.35]
const STEM := [0.48,0.236,0.353,0.44,0.335]
const SPECIES := [Color("f2efbd"),Color("e7f8d2"),Color("b5dbc0"),Color("cedecc"),Color.WHITE]

var _ink := ShaderMaterial.new()
var _rng := RandomNumberGenerator.new()
var _vertices := PackedVector3Array()
var _normals := PackedVector3Array()
var _uv := PackedVector2Array()
var _flex := PackedVector2Array()
var _colors := PackedColorArray()
var _index := PackedInt32Array()
var _species := OAK
var _last_season := -1

func create() -> Dictionary:
	_ink.shader = preload("res://shaders/vegetation/grove.gdshader")
	_ink.set_shader_parameter("foliage",preload("res://assets/vegetation/grove.png"))
	var flora := []
	var distant := []
	for id in 5:
		_species = id
		_rng.seed = 8647 + id * 17
		if id == SPRUCE:
			_spruce(false)
		else:
			_deciduous(false)
		flora.append(_finish())
		if id == SPRUCE:
			_spruce(true)
		else:
			_deciduous(true)
		distant.append(_finish())
	_meadow(false)
	flora.append(_finish())
	_meadow(true)
	flora.append(_finish())
	season(0)
	return {"flora":flora,"distant":distant}

func season(value: int) -> void:
	var i := clampi(value,0,3)
	if _last_season == i: return
	_last_season = i
	_ink.set_shader_parameter("crown_tint", [Vector3(1.06,1.14,1.0),Vector3(0.98,1.02,0.9),Vector3(1.76,0.79,0.47),Vector3(1.04,0.89,1.05)][i])
	_ink.set_shader_parameter("fir_tint", [Vector3(1.07,1.12,0.98),Vector3.ONE,Vector3(1.16,0.96,0.84),Vector3(1.03,1.08,1.28)][i])
	_ink.set_shader_parameter("meadow_tint", [Vector3(1.0,1.05,0.94),Vector3(1.23,1.15,1.04),Vector3(1.24,0.97,0.89),Vector3(1.11,1.02,1.36)][i])
	_ink.set_shader_parameter("frost",float(i == 3))

func _vertex(p: Vector3, normal: Vector3, uv: Vector2, color: Color, wind: float, kind: float) -> void:
	_vertices.append(p)
	_normals.append(normal)
	_uv.append(uv / 1024.0)
	_colors.append(color)
	_flex.append(Vector2(wind,kind))

func _face(a: int, b: int, c: int, d: int) -> void:
	_index.append(a)
	_index.append(b)
	_index.append(c)
	_index.append(a)
	_index.append(c)
	_index.append(d)

func _finish() -> ArrayMesh:
	var shape := ArrayMesh.new()
	var data := []
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX] = _vertices
	data[Mesh.ARRAY_NORMAL] = _normals
	data[Mesh.ARRAY_TEX_UV] = _uv
	data[Mesh.ARRAY_TEX_UV2] = _flex
	data[Mesh.ARRAY_COLOR] = _colors
	data[Mesh.ARRAY_INDEX] = _index
	shape.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	shape.surface_set_material(0,_ink)
	_vertices.clear()
	_normals.clear()
	_uv.clear()
	_flex.clear()
	_colors.clear()
	_index.clear()
	return shape

func _ray(a: float) -> Vector3:
	return Vector3(cos(a),0,sin(a))

func _limb(points: Array, widths: Array, n: int, root := false) -> void:
	var rect := SILVER if _species == BIRCH and not root else BARK
	var offset := _vertices.size()
	var base: Vector3 = (points[-1]-points[0]).normalized()
	var across := Vector3.FORWARD if absf(base.z)<0.9 else Vector3.RIGHT
	var phase := _rng.randf()*TAU
	for j in points.size():
		var tangent: Vector3 = (points[mini(j+1,points.size()-1)] - points[maxi(0,j-1)]).normalized()
		var side := across.cross(tangent).normalized()
		var up := tangent.cross(side)
		var p: Vector3 = points[j]
		var t := float(j)/(points.size()-1)
		for i in n+1:
			var a := TAU*i/n
			var normal := side*cos(a)+up*sin(a)
			var radius := float(widths[j])*(1+0.1*sin(a*3+phase)+0.053*cos(a*5+phase+t))
			var uv := rect.position+rect.size*Vector2(float(i)/n,1-t)
			var shade := lerpf(0.55,1.0,smoothstep(-0.1,1.42,p.y))
			var color := Color(shade,shade,shade) if not root else Color("d2dabb")
			_vertex(p+normal*radius,normal,uv,color,0.0,0)
			if j>0 and i>0:
				var k := offset+j*(n+1)+i
				_face(k-n-2,k-1,k,k-n-1)

func _spray(p: Vector3, reach: Vector3, side: Vector3, normal: Vector3, uv_rect: Rect2, shade: Color, wind: float, kind: int, arch := 0.0) -> void:
	# Side panels bend down along the midrib. Near trees stay readable from above.
	var cols := 2 if arch!=0 else 1
	var offset := _vertices.size()
	for i in cols+1:
		var t := float(i)/cols
		var bend := normal * (-absf(t-0.5)*2*arch)
		var across := side*(t-0.5)
		var face := (normal + side.normalized()*(t-0.5)*0.52).normalized()
		var u := uv_rect.position.x + uv_rect.size.x*t
		_vertex(p+across+bend*0.55,face,Vector2(u,uv_rect.end.y),shade.darkened(0.23),0,kind)
		_vertex(p+reach+across+bend,face,Vector2(u,uv_rect.position.y),shade,wind,kind)
		if i>0:
			var j := offset+i*2
			_face(j-2,j-1,j+1,j)

func _stem(lod: bool) -> Vector3:
	var height: float = HEIGHT[_species]
	var r: float = STEM[_species]
	var lean := _ray(_species*1.1+1.57)*height*(0.014 if _species==SPRUCE else 0.054)
	if lod:
		_limb([Vector3.DOWN*0.46,Vector3.UP*height*0.84+lean],[r*0.97,r*0.15],4)
		return lean
	var nodes := []
	var widths := []
	var fractions := [-0.06,0.017,0.09,0.23,0.37,0.53,0.69,0.89]
	var ratio := [1.8,1.47,1.02,0.86,0.73,0.57,0.37,0.06]
	for i in fractions.size():
		var f: float = fractions[i]
		var c := _ray(2+i*1.3)*r*minf(0.28,0.8*f)
		nodes.append(Vector3.UP*height*f + lean*f + c)
		widths.append(r*ratio[i])
	_limb(nodes,widths,10)
	for i in 8:
		var dir := _ray(i*TAU/8+_rng.randf_range(-0.28,0.28))
		var root_length := r*_rng.randf_range(2.1,4.3)
		var turn := Vector3.UP.cross(dir)*_rng.randf_range(-0.25,0.25)
		_limb([dir*r*0.38+Vector3.UP*r*1.88,dir*r*1.18+Vector3.UP*r*0.37,dir*root_length+turn-Vector3.UP*0.2],[r*0.48,r*0.39,r*0.11],5,true)
	return lean

func _deciduous(lod: bool) -> void:
	var h: float = HEIGHT[_species]
	var w: float = SPREAD[_species]
	var lean := _stem(lod)
	var tint: Color = SPECIES[_species]
	var count := 10 if lod else 15
	for i in count:
		var f := float(i)/(count-1)
		var a := i*GOLDEN_ANGLE+_rng.randf_range(-0.32,0.32)
		var outward := _ray(a)
		var side := Vector3.UP.cross(outward)
		var radial := sqrt(1.01-pow(f,3.5))
		if _species==BIRCH: radial = pow(1-f*0.98,0.64)
		var rise := lerpf(0.26,0.78,f)
		var p := Vector3.UP*h*rise+lean*rise
		var radius := w*radial*_rng.randf_range(0.68,1.0)
		var height := h*(0.52+0.39*f)+_rng.randf_range(-0.3,0.3)
		var q := lean*rise+outward*radius*0.59+Vector3.UP*height
		if lod:
			var normal := (outward*radial+Vector3.UP*0.95).normalized()
			var scale := maxf(0.48,radial)
			_spray(p-Vector3.UP*0.5,outward*(radius*1.1)+Vector3.UP*h*0.35,(side*w*1.42*scale).rotated(outward,0.29*sin(a)),normal,LEAF,tint,0.035,1)
			_spray(q-outward*radius*0.27-Vector3.UP*h*0.16,Vector3.UP*h*0.36+outward*radius*0.27,side*w*1.1*scale,normal,LEAF,tint,0.035,1)
			continue
		var trunk_r: float = STEM[_species]
		var thickness := lerpf(trunk_r*0.48,trunk_r*0.11,f)
		var knuckle := p.lerp(q,0.5) + side*_rng.randf_range(-0.24,0.24) + Vector3.DOWN*0.28
		var elbow := knuckle.lerp(q,0.69)+outward*0.23
		_limb([p,knuckle,elbow,q],[thickness,thickness*0.81,thickness*0.42,0.027],6)
		var breadth := w*lerpf(0.64,0.45,f)
		for j in 3:
			var fan := outward.rotated(Vector3.UP,(j-1)*0.96)
			var across := Vector3.UP.cross(fan)
			var base := q.lerp(knuckle,0.23) + fan*breadth*0.27
			if j!=1:
				var twig_mid := knuckle.lerp(base,0.52)+fan*0.27
				_limb([knuckle,twig_mid,base],[thickness*0.55,thickness*0.36,0.011],4)
			var normal := (fan*0.75+Vector3.UP*(0.45+f)).normalized()
			for k in 2:
				var head := fan.rotated(Vector3.UP,_rng.randf_range(-0.55,0.55))
				var s := breadth*_rng.randf_range(0.79,1.29)
				var slope := _rng.randf_range(0.07,0.68) if k==0 else _rng.randf_range(0.87,1.58)
				var reach := (head*cos(slope)+Vector3.UP*sin(slope))*s
				var roll := (0.47+0.34*cos(a*3.7+j))*signf(sin(a*11.8+k+0.1))
				var card_width := Vector3.UP.cross(head).rotated(reach.normalized(),roll)*s*1.15
				var start := base-head*s*0.31-Vector3.UP*s*0.16
				var bright := _rng.randf_range(0.02,0.22)*(1.0-f*0.87)
				_spray(start,reach,card_width,normal,LEAF,tint.darkened(bright),0.078,1,s*0.165)
			if j==1 and _species!=WILLOW:
				var droop := (outward*0.64-Vector3.UP*0.46)*breadth
				var width := side.rotated(outward,0.58*cos(a))*breadth*0.87
				_spray(base+Vector3.UP*0.14,droop,width,normal,LEAF,tint.darkened(0.15),0.089,1,0.18)
			if _species==WILLOW and f<0.78:
				var top := base + fan*0.54
				var drop := _rng.randf_range(1.45,3.44)
				_spray(top,Vector3.DOWN*drop+fan*0.62,across*1.42,normal,CATKIN,tint,0.18,1,0.15)

	# A few sheltering twigs over the leader hide the whorl from the map camera.
	var apex := lean + Vector3.UP*h*0.924
	for i in (3 if lod else 5):
		var radial := _ray(0.6+GOLDEN_ANGLE*i)
		var direction := radial*w*0.52 + Vector3.UP*(0.4+0.19*sin(i*5.6))
		_spray(apex-radial*0.54,direction,radial.cross(Vector3.UP)*w*0.45,Vector3.UP,LEAF,tint,0.051,1,0.0 if lod else 0.22)

func _spruce(lod: bool) -> void:
	var h: float = HEIGHT[SPRUCE]
	var lean := _stem(lod)
	var count := 26 if lod else 69
	for i in count:
		var f := float(i)/(count-1)
		var a := GOLDEN_ANGLE*i+_rng.randf_range(-0.1,0.1)
		var dir := _ray(a)
		var side := Vector3.UP.cross(dir)
		var p := (Vector3.UP*h+lean)*(0.247+0.75*f)
		var d := lerpf(2.85,0.47,f)*_rng.randf_range(0.86,1.09)
		var pitch := lerpf(-0.24,0.44,pow(f,2.5))+_rng.randf_range(-0.18,0.09)
		var axis := (dir*cos(pitch)+Vector3.UP*sin(pitch))*d
		var normal := (dir*0.77+Vector3.UP).normalized()
		var tint := Color.WHITE.darkened((1-f)*0.25)
		var roll := sin(a*11)*0.57
		if lod:
			_spray(p+Vector3.UP*d*0.48,dir*d*1.13-Vector3.UP*d*0.98,side.rotated(dir,roll)*d*1.96,normal,FIR,tint,0.03,2)
			if i%2==0:
				_spray(p+dir*d*0.49-Vector3.UP*d*0.27,Vector3.UP*d*0.93-dir*d*0.37,side*d*1.56,normal,FIR,tint,0.02,2)
			continue
		var bend := p+axis*0.55+Vector3.DOWN*d*0.066
		var width := lerpf(0.075,0.018,f)
		if i%2==0: _limb([p,bend,p+axis*0.86],[width,width*0.77,0.009],4)
		_spray(p,axis,side.rotated(dir,roll)*d*1.1,normal,FIR,tint,0.076,2,0.28*d)
		var drape := Vector3.DOWN*d*0.65+dir*d*0.84
		_spray(p+Vector3.UP*d*0.25+dir*d*0.16,drape,side*d*1.25,normal,FIR,tint,0.068,2,0.21*d)
		if i%3!=2:
			var tassel := Vector3.DOWN*d*0.43+dir*d*0.24
			_spray(bend+axis*0.21+Vector3.UP*0.1,tassel,side*d*0.77,normal,FIR,tint,0.076,2,0.10*d)
	_spray(lean+Vector3.UP*h*0.87,Vector3.UP*h*0.19,Vector3.RIGHT*1.41,Vector3.UP,FIR,Color.WHITE,0.04,2)
	_spray(lean+Vector3.UP*h*0.87,Vector3.UP*h*0.19,Vector3.FORWARD*1.41,Vector3.UP,FIR,Color.WHITE,0.04,2)

func _meadow(cereal: bool) -> void:
	var count := 8 if cereal else 4
	for i in count:
		var ray := _ray(i*GOLDEN_ANGLE)
		var p := ray * (_rng.randf_range(0.08,0.42) if cereal else _rng.randf_range(0.08,0.21)) - Vector3.UP*0.04
		var size := _rng.randf_range(0.88,1.13)
		var tall := (1.22 if cereal else (0.59 if i==0 else 0.35))*size
		var wide := 0.69 if cereal else 0.5
		var uv := SPIKE if cereal else (STRAW if i==0 else BLADE)
		var reach := Vector3.UP*tall+ray*_rng.randf_range(0.045,0.27)
		_spray(p,reach,Vector3.UP.cross(ray)*wide,Vector3.UP,uv,Color.WHITE,0.088 if cereal else 0.048,4 if cereal else 3)
