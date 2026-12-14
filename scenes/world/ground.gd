extends Node3D
## Static surface shared by every view. Shape follows Land, except for the wet lip
## of each bank. Foot traffic and contact shade use a small world-space mask.
const SOIL := preload("res://shaders/terrain/soil.gdshader")
const FLOW := preload("res://shaders/water/flow.gdshader")
const ROCKS := preload("res://assets/terrain/cascalho.png")
const GRASS := preload("res://assets/terrain/prado.png")
const EARTH := preload("res://assets/terrain/trilha.png")
const WEATHER := preload("res://assets/terrain/fluxo.png")
const TINTS := [Vector3(0.92,1.0,0.98),Vector3(1.12,0.97,0.84),Vector3(1.24,0.86,0.81),Vector3(0.97,0.95,1.05)]
const MASK_SIZE := 2048
const PX_PER_METER := MASK_SIZE / (2.0 * Land.EDGE)
const WATER_LEVEL := -0.71
var _soil := ShaderMaterial.new()
var _water := ShaderMaterial.new()
var _print := Image.create_empty(MASK_SIZE,MASK_SIZE,false,Image.FORMAT_RG8)
var _tracks: ImageTexture
var _quality := 2
var _season := 0
var _rng := RandomNumberGenerator.new()
var _crossings: Array[float] = [Land.CROSSING]
var _shore: Array[Node3D] = []
var _school: Array[Node3D] = []
var _plants: Array[Node3D] = []
var _leaves: Array[Node3D] = []
var _clock := 0.0

func _ready() -> void:
	_rng.seed = 1327
	_soil.shader = SOIL
	_soil.set_shader_parameter("river_x",Land.RIVER)
	_soil.set_shader_parameter("crossing_z",Land.CROSSING)
	_soil.set_shader_parameter("dirt",EARTH)
	_soil.set_shader_parameter("grass",GRASS)
	_soil.set_shader_parameter("gravel",ROCKS)
	_soil.set_shader_parameter("weather",WEATHER)
	_update_tracks()
	_water.shader = FLOW
	_water.set_shader_parameter("weather",WEATHER)
	_water.set_shader_parameter("river_x",Land.RIVER)
	_land()
	_river()
	_banks()
	_wildlife()
	quality(_quality)
	season(_season)

func quality(value: int) -> void:
	_quality = clampi(value,0,4)
	if _soil.shader == null: return
	_soil.set_shader_parameter("fine",_quality>=1)
	_water.set_shader_parameter("ripples",_quality>=2)
	for plant in _plants:
		plant.visible = _quality>0
	for i in _school.size():
		_school[i].visible = i < _quality*3
	for i in _leaves.size():
		_leaves[i].visible = i < _quality*3
	set_process(_quality>0)

func season(value: int) -> void:
	_season = posmod(value,4)
	if _soil.shader == null: return
	_soil.set_shader_parameter("turf_tint",TINTS[_season])
	_soil.set_shader_parameter("frost",0.52 if _season==3 else 0.0)

func _update_tracks() -> void:
	if _tracks == null:
		_tracks = ImageTexture.create_from_image(_print)
		_soil.set_shader_parameter("use_map",_tracks)
	else:
		_tracks.update(_print)

func set_buildings(buildings: Array) -> void:
	_print.fill(Color.BLACK)
	var crossings: Array[float] = []
	for b in buildings:
		if b.kind=="bridge":
			crossings.append(b.pos.y)
			continue
		var center: Vector2 = b.pos
		var radius: float = Catalog.ITEMS[b.kind][1]
		var half := Vector2.ONE * radius * 0.60
		if b.kind=="road": half = Vector2(1.14,2.61)
		var origin := Vector2i(((center+Vector2.ONE*Land.EDGE)*PX_PER_METER).round())
		var size := ceili((radius+3.0)*PX_PER_METER)
		for y in range(maxi(0,origin.y-size),mini(MASK_SIZE,origin.y+size+1)):
			for x in range(maxi(0,origin.x-size),mini(MASK_SIZE,origin.x+size+1)):
				var p := (Vector2(x+0.5,y+0.5)/PX_PER_METER-Vector2.ONE*Land.EDGE-center).rotated(b.yaw)
				var shade := _print.get_pixel(x,y)
				var border := p.abs()-half
				var edge := maxf(border.x,border.y)
				var amount := 1.0 - smoothstep(-0.42,1.42,edge)
				if b.kind=="road":
					amount = 1.0 - smoothstep(-0.41,0.49,edge)
				else:
					if b.kind in ["mill","well","quarry"]:
						edge = p.length() - radius*0.57
					var footpath := absf(p.x) + maxf(0.0,maxf(-p.y,p.y-radius-0.7))
					amount = maxf(amount,1.0-smoothstep(0.53,2.2,footpath))
					shade.g = maxf(shade.g,1.0 - smoothstep(-0.42,0.72,edge))
				shade.r = maxf(shade.r, amount)
				_print.set_pixel(x,y,shade)
	_update_tracks()
	if crossings!=_crossings and is_node_ready():
		_crossings = crossings
		_banks()

# A small warp near the high-water mark. Past 9.5 m the original dry-land
# height is exact, preserving builds, bridge endpoints and the walkable map.
func _lip(z: float) -> float:
	return sin(z*0.47)*0.58 + cos(z*0.21)*0.53 + sin(z*1.5)*0.12

func _width(z: float, side: float) -> float:
	return 6.94 + sin(z*0.82 + side*0.94)*0.23

func _height(p: Vector2) -> float:
	var dist := absf(p.x-Land.RIVER)
	if dist>9.5 or dist<=4.0: return Land.height(p)
	var side := signf(p.x-Land.RIVER)
	var at_water := _width(p.y,side)+_lip(p.y)*side
	var d := remap(dist,4.0,at_water,4.0,6.84) if dist<at_water else remap(dist,at_water,9.5,6.84,9.5)
	return Land.height(Vector2(Land.RIVER+side*d,p.y))

func _axis(sideways: bool) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	for i in range(-500,501):
		if sideways and absf(i-Land.RIVER)<10:
			out.append(i)
			out.append(i+0.5)
		elif i%5==0 or absi(i)<60 or (not sideways and absi(i)<90):
			out.append(i)
	return out

func _land() -> void:
	var xs := _axis(true)
	var zs := _axis(false)
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var stride := xs.size()
	verts.resize(stride*zs.size())
	norms.resize(verts.size())
	for iz in zs.size():
		for ix in stride:
			var p := Vector2(xs[ix],zs[iz])
			var index := iz*stride+ix
			verts[index] = Vector3(p.x,_height(p),p.y)
	for iz in zs.size():
		for ix in stride:
			var index := iz*stride+ix
			var side := verts[index+int(ix<stride-1)] - verts[index-int(ix>0)]
			var depth := verts[index+stride*int(iz<zs.size()-1)] - verts[index-stride*int(iz>0)]
			norms[index] = depth.cross(side).normalized()
	# Split immutable geometry so off-camera tiles can be culled independently.
	# Copy normals from the continuous surface to avoid hard seams.
	const STEP := 64
	for iz in range(0,zs.size()-1,STEP):
		for ix in range(0,stride-1,STEP):
			var width := mini(STEP+1,stride-ix)
			var rows := mini(STEP+1,zs.size()-iz)
			var section := PackedVector3Array()
			var shading := PackedVector3Array()
			for row in rows:
				var begin := (iz+row)*stride+ix
				section.append_array(verts.slice(begin,begin+width))
				shading.append_array(norms.slice(begin,begin+width))
			_tile(section,shading,width,rows)

func _tile(verts: PackedVector3Array, norms: PackedVector3Array, stride: int, rows: int) -> void:
	var indices := PackedInt32Array()
	indices.resize((stride-1)*(rows-1)*6)
	for iz in rows-1:
		for ix in stride-1:
			var index := iz*stride+ix
			var offset := (iz*(stride-1)+ix)*6
			indices[offset] = index
			indices[offset+1] = index+1
			indices[offset+2] = index+stride
			indices[offset+3] = index+1
			indices[offset+4] = index+stride+1
			indices[offset+5] = index+stride
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = norms
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	var soil := MeshInstance3D.new()
	soil.mesh = mesh
	soil.material_override = _soil
	soil.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	soil.name = "Vale"
	add_child(soil)

func _river() -> void:
	var plane := PlaneMesh.new()
	plane.size = Vector2(18.5,1000)
	plane.subdivide_width = 14
	plane.subdivide_depth = 699
	plane.center_offset = Vector3(Land.RIVER,WATER_LEVEL,0.0)
	var river := MeshInstance3D.new()
	river.mesh = plane
	river.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	river.material_override = _water
	river.name = "Ribeira"
	add_child(river)

func _pebble(g: Geometry, p: Vector3, length: float) -> void:
	var h := _rng.randf_range(0.36,0.67)*length
	var w := _rng.randf_range(0.51,0.77)*length
	var material: Color = [Color("737663"),Color("8f826a"),Color("857f70"),Color("746858")][_rng.randi_range(0,3)]
	var angle := _rng.randf()*TAU
	var tilt := _rng.randf_range(0.35,0.87)
	var top := p + Vector3(0.08*length,h,0)
	var moss := p.y>WATER_LEVEL-0.11 and _rng.randf()<0.36
	var lo: Array[Vector3] = []
	var hi: Array[Vector3] = []
	for i in 8:
		var a := angle + TAU*i/8 + _rng.randf_range(-0.09,0.09)
		var radial := Vector3(w*cos(a),0,length*sin(a))*_rng.randf_range(0.78,1.21)
		lo.append(p+radial+Vector3.DOWN*h*0.48)
		hi.append(p+radial*tilt+Vector3.UP*h*_rng.randf_range(0.41,0.92))
	for i in 8:
		var j := (i+1)%8
		var tint := material.darkened(_rng.randf_range(0.02,0.12))
		g.quad(lo[i],hi[i],hi[j],lo[j],tint)
		g.tri(hi[i],top,hi[j], Color("73783b").darkened(_rng.randf()*0.15) if moss and i<6 else material.lightened(0.07))

func _rushes(g: Geometry, p: Vector3) -> void:
	var height := _rng.randf_range(0.42,1.04)
	var leaf: Color = [Color("6c7e35"),Color("81894a"),Color("a7a249"),Color("638045")][_rng.randi_range(0,3)]
	for i in 11:
		var a := TAU*_rng.randf()
		var tangent := Vector3(cos(a),0,sin(a))
		var foot := p + tangent * _rng.randf_range(0.02,0.14) - Vector3.UP*0.09
		var span := Vector3(tangent.z,0,-tangent.x)*_rng.randf_range(0.014,0.036)
		var h := height*_rng.randf_range(0.47,1.02)
		var direction := tangent*h*_rng.randf_range(0.07,0.42)
		var mid := foot + Vector3.UP*h*0.72 + direction*0.51
		var tip := foot + Vector3.UP*h + direction
		g.quad(foot-span,mid-span,mid+span,foot+span,leaf.darkened(_rng.randf()*0.21))
		g.tri(mid-span,tip,mid+span,leaf.lightened(_rng.randf()*0.1))
	if height>0.65:
		var shoot := p+Vector3.UP*height*1.07
		g.beam(p,shoot,0.015,Color("95a64a"))
		g.pole(shoot,0.028,0.021,0.19,Color("70422c"),5)
		g.pole(shoot+Vector3.UP*0.133,0.009,0.004,0.086,Color("c9a05d"),4)

func _banks() -> void:
	_rng.seed = 1327
	for node in _shore:
		node.queue_free()
	_shore.clear()
	_plants.clear()
	for parcel in range(-10,10):
		var stones := Geometry.new()
		var reeds := Geometry.new()
		var local := absi(parcel)<=2
		for j in (29 if local else 12):
			var z := _rng.randf_range(parcel*50,parcel*50+50)
			var side := 1.0 if _rng.randf()<0.5 else -1.0
			if _near_bridge(z): continue
			for k in _rng.randi_range(3,7):
				var v := z + _rng.randf_range(-0.95,0.95)
				var margin := _width(v,side) + _rng.randf_range(-1.5,1.25)
				var pos := Vector2(Land.RIVER+side*margin+_lip(v),v)
				var length := _rng.randf_range(0.28,0.69) if k==0 else _rng.randf_range(0.05,0.24)
				_pebble(stones,Vector3(pos.x,_height(pos),pos.y),length)
			for k in _rng.randi_range(1,7):
				var v := z + _rng.randf_range(-1.22,1.22)
				var margin := _width(v,side) + _rng.randf_range(-0.32,1.78)
				var pos := Vector2(Land.RIVER+side*margin+_lip(v),v)
				_rushes(reeds, Vector3(pos.x,_height(pos),pos.y))
		var plants := reeds.spawn(self)
		plants.visibility_range_end = 135.0
		plants.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var group := stones.spawn(self)
		group.visibility_range_end = 185.0
		_shore.append(plants)
		_shore.append(group)
		_plants.append(plants)
		plants.visible = _quality>0

func _near_bridge(z: float) -> bool:
	for location in _crossings:
		if absf(location-z)<3.5: return true
	return false

func _wildlife() -> void:
	# Tiny trout swimming under the surface with forked tails.
	var trout := Geometry.new()
	var line := Color("40554c")
	trout.rock(Vector3.ZERO,Vector3(0.112,0.124,0.41),line)
	for side in [-1.0,1.0]:
		trout.tri(Vector3(side*0.04,0,-0.05),Vector3(side*0.112,-0.013,0.065),Vector3(side*0.025,0,0.042),Color("8c704a"))
		trout.tri(Vector3(0,0,0.106),Vector3(side*0.076,0,0.268),Vector3(0,0,0.209),line)
	var tin := trout.mesh()
	for i in 12:
		var fish := MeshInstance3D.new()
		fish.mesh = tin
		fish.scale = Vector3.ONE*_rng.randf_range(0.61,1.24)
		fish.visibility_range_end = 45
		fish.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(fish)
		_school.append(fish)
		var leaf := Geometry.new()
		var tint: Color = [Color("cd8c39"),Color("83903c"),Color("b0924b")][i%3]
		leaf.quad(Vector3(-0.07,0,0),Vector3(0,0,0.034),Vector3(0.054,0,0),Vector3(0,0,-0.031),tint)
		var twig := leaf.spawn(self)
		twig.visibility_range_end = 43
		twig.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_leaves.append(twig)

func _process(dt: float) -> void:
	_clock += dt
	for i in mini(_quality*3,_school.size()):
		var t := _clock * (0.41+0.007*i) + 0.33*i
		var offset := Land.RIVER + (i%3-1)*2.66
		_school[i].position = Vector3(offset+sin(t)*1.15,WATER_LEVEL-0.17+sin(t*2.0)*0.016,Land.CROSSING+7.0*sin(t*0.37)+i-4.8)
		_school[i].rotation.y = atan2(-1.15*cos(t),-2.59*cos(t*0.37))+0.12*sin(t*17.0)
		_leaves[i].position = Vector3(offset+sin(t*0.83),WATER_LEVEL+0.026+0.011*cos(t*2.0),Land.CROSSING+24-fposmod(_clock*0.53+i*15.81,48))
		_leaves[i].rotation.y = sin(t)*2.0
