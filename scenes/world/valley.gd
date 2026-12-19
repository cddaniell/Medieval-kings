class_name Valley
extends Node3D

var rng := RandomNumberGenerator.new()
var chunks := {}
var active := {}
var flora := []
var distant := []
var clearings := {}
var wall_clearings := {}
var trunks := {}
var structures := {}
var shadow_material := StandardMaterial3D.new()
var wheels := []
var lamps: Array[OmniLight3D] = []
var weather := preload("res://scenes/world/weather.gd").new()
var light := DirectionalLight3D.new()
var env := Environment.new()
var grass := true
var previous := Vector2i(999,999)
var contacts := preload("res://scenes/world/contact.gd").new()
var ground := preload("res://scenes/world/ground.gd").new()
var embers := preload("res://scenes/world/embers.gd").new()
var fauna := preload("res://scenes/world/fauna.gd").new()
const CELL := 50
const LEAVES := [Color("5b773b"),Color("8b9a42"),Color("3d632f"),Color("b2ae48")]

func _ready() -> void:
	rng.seed = 1367
	lighting()
	add_child(ground)
	add_child(weather)
	add_child(contacts)
	add_child(fauna)
	add_child(embers)
	vegetation()
	decorate()
	stream(Vector2.ZERO)

var atmosphere := ShaderMaterial.new()
var tier := 2
var season := 0
var view_height := 0.0
var day_factor := 1.0
func lighting() -> void:
	add_child(light)
	light.shadow_enabled = true
	light.directional_shadow_max_distance = 68
	light.directional_shadow_blend_splits = true
	light.shadow_normal_bias = 0.82
	light.shadow_bias = 0.045
	light.shadow_blur = 1.34
	env.adjustment_enabled = true
	env.adjustment_saturation = 0.9
	env.adjustment_contrast = 1.04
	var environment := WorldEnvironment.new()
	environment.environment = env
	add_child(environment)
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.radiance_size = Sky.RADIANCE_SIZE_32
	atmosphere.shader = preload("res://shaders/atmosphere/horizon.gdshader")
	atmosphere.set_shader_parameter("noise_map",preload("res://assets/environment/clouds.png"))
	env.sky.sky_material = atmosphere
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.fog_enabled = true
	env.fog_sky_affect = 0.04
	env.fog_sun_scatter = 0.1
	sun(9)

func sun(hour: float) -> void:
	var phase := (hour-6)*PI/12
	var height := sin(phase)
	var intensity := smoothstep(-0.20,0.31,height)
	day_factor = intensity
	var twilight := 1.0-smoothstep(0.04,0.59,absf(height))
	light.rotation = Vector3(-maxf(0.09,height*0.97),-1.29+phase*0.75,0)
	for lamp in lamps:
		lamp.visible = intensity<0.84
		lamp.light_energy = 2.85*(1-intensity)
	light.light_energy = 0.69*intensity*(1.0-0.69*weather.cover)
	light.light_color = Color("ff884d").lerp(Color("ffe8bc"),smoothstep(0.03,0.82,height))
	env.ambient_light_color = Color("9cb1ed").lerp(Color("d5e1fe"),intensity)
	env.ambient_light_energy = lerpf(0.24,0.38+0.054*weather.cover,intensity)
	env.fog_density = (1.+weather.cover*1.6)*lerpf(0.0033,0.007,twilight)*lerpf(1.0,0.33,smoothstep(15.0,55.0,view_height))
	env.fog_light_color = Color("5069a5").lerp(Color("d6e1e2").lerp(Color("ffbc89"),twilight),intensity)
	env.fog_light_energy = lerpf(0.35,0.85,intensity)
	atmosphere.set_shader_parameter("sunlight",intensity)
	atmosphere.set_shader_parameter("dusk",twilight)
	atmosphere.set_shader_parameter("sun_dir",light.basis.z)
	if Craft.pigments: Craft.pigments.set_shader_parameter("darkness",1.0-intensity)

var grove := preload("res://scenes/world/grove.gd").new()
func vegetation() -> void:
	var atlas := grove.create()
	flora = atlas.flora
	distant = atlas.distant
	for i in 10600:
		var p := Vector2(rng.randf_range(-498,498),rng.randf_range(-498,498))
		if absf(p.x-38)<9 or Land.road(p) or Land.field(p) or p.length()<34: continue
		if sin(p.x*0.07)+cos(p.y*0.075)<0.25 and rng.randf()>0.13: continue
		plant(p,4 if rng.randf()<0.66 else rng.randi_range(0,3),rng.randf_range(0.86,1.23))
	for pair in [[-8,10,0],[-10,0,2],[12,3,0],[13,-10,2],[-12,-10,1],[-20,17,2],[-11,24,0],[17,22,2],[5,-28,1],[9,-29,2],[-16,-30,0],[-4,-41,4],[29,8,3],[46,-18,3],[29,-24,3],[-5,15,0]]:
		plant(Vector2(pair[0],pair[1]),pair[2],rng.randf_range(0.98,1.15))
	for i in 11600:
		var p := Vector2(rng.randf_range(-73,73),rng.randf_range(-73,73))
		if Land.road(p) or Land.field(p) or Land.water(p): continue
		plant(p,5,rng.randf_range(0.65,1.3))
	for i in 4:
		flora.append(preload("res://scenes/world/wildflowers.gd").bouquet([Color("fff2cf"),Color("eb4928"),Color("ffbe35"),Color("957bc3")][i],i))
	for i in 810:
		var p := Vector2(rng.randf_range(-33,32),rng.randf_range(-36,39))
		if not Land.road(p) and not Land.field(p): plant(p,7+i%4,rng.randf_range(0.6,1.08))
	for i in 230:
		var z := rng.randf_range(-12.0,22.0)
		var p := Vector2(Land.path_x(z)+(1 if i%2 else -1)*rng.randf_range(2.12,3.6),z)
		plant(p,5,rng.randf_range(0.78,1.38))
		if i%3==1: plant(p,7+i%4,rng.randf_range(0.7,1.06))
	for x in range(-34,-13):
		for z in range(-23,-4): plant(Vector2(x,z),6,1.0)

func plant(p: Vector2, type: int, size: float) -> void:
	var key := Vector2i((p/CELL).floor())
	if type<5:
		var bin_id := Vector2i((p/5).floor())
		if not trunks.has(bin_id): trunks[bin_id] = []
		trunks[bin_id].append(p)
	if not chunks.has(key): chunks[key] = {}
	if not chunks[key].has(type): chunks[key][type] = []
	chunks[key][type].append(Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3.ONE*size),Land.at(p)))

func stream(center: Vector2) -> void:
	var cell := Vector2i((center/CELL).floor())
	if cell==previous: return
	previous = cell
	for key in active.keys():
		if (Vector2(key)-Vector2(cell)).length()>5.9:
			active[key].queue_free()
			active.erase(key)
	for key in chunks:
		if active.has(key) or (Vector2(key)-Vector2(cell)).length()>5.8: continue
		var batch := Node3D.new()
		active[key] = batch
		add_child(batch)
		for id in chunks[key]:
			if id==5 and not grass: continue
			if id>6 and (tier==0 or season==3): continue
			var points: Array = []
			for transform3d: Transform3D in chunks[key][id]:
				var spot := Vector2(transform3d.origin.x,transform3d.origin.z)
				if id==5 and tier<3 and sin(spot.x*16+spot.y)>(tier-1)*0.38: continue
				if not cleared(spot,key): points.append(transform3d)
			if points.is_empty(): continue
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = flora[id]
			mm.instance_count = points.size()
			for j in points.size(): mm.set_instance_transform(j,points[j])
			var node := MultiMeshInstance3D.new()
			node.multimesh = mm
			if id>=5:
				node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				node.visibility_range_end = 200.0 if id==6 else 40.0+tier*13.0
			batch.add_child(node)
			if id<5:
				node.visibility_range_end = 34+tier*15
				var far_node := MultiMeshInstance3D.new()
				var far_batch := MultiMesh.new()
				far_batch.transform_format = MultiMesh.TRANSFORM_3D
				far_batch.mesh = distant[id]
				far_batch.instance_count = mm.instance_count
				for j in points.size(): far_batch.set_instance_transform(j,points[j])
				far_node.multimesh = far_batch
				far_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				far_node.visibility_range_begin = 34+tier*15
				batch.add_child(far_node)

func clear_walls(walls: Array) -> void:
	var old := wall_clearings.keys()
	wall_clearings.clear()
	for w in walls:
		var count := ceili(Settlement.Walls.length_built(w)/3.0)
		for i in count+1:
			var p := Settlement.Walls.point(w,float(i)/count)
			for x in range(floori((p.x-3.5)/CELL),floori((p.x+3.5)/CELL)+1):
				for z in range(floori((p.y-3.5)/CELL),floori((p.y+3.5)/CELL)+1):
					var key := Vector2i(x,z)
					if not wall_clearings.has(key): wall_clearings[key] = []
					wall_clearings[key].append(p)
	for key in old+wall_clearings.keys():
		if active.has(key):
			active[key].queue_free()
			active.erase(key)
	previous = Vector2i(999,999)

func cleared(p: Vector2,key: Vector2i) -> bool:
	for centre in wall_clearings.get(key,[]):
		if p.distance_squared_to(centre)<12.25: return true
	for circle in clearings.get(key,[]):
		if p.distance_squared_to(circle[0])<circle[1]: return true
	return false

func at_trunk(p: Vector2) -> bool:
	var bin_id := Vector2i((p/5).floor())
	for dx in range(-1,2):
		for dz in range(-1,2):
			for trunk in trunks.get(bin_id+Vector2i(dx,dz),[]):
				if p.distance_squared_to(trunk)<0.34 and not cleared(trunk,Vector2i((trunk/CELL).floor())):
					return true
	return false

func clear_site(b: Dictionary) -> void:
	var r := 3.0 if b.kind=="road" else float(Catalog.ITEMS[b.kind][1])
	var p: Vector2 = b.pos
	for x in range(floori((p.x-r)/CELL),floori((p.x+r)/CELL)+1):
		for y in range(floori((p.y-r)/CELL),floori((p.y+r)/CELL)+1):
			var key := Vector2i(x,y)
			if not clearings.has(key): clearings[key] = []
			clearings[key].append([p,r*r])
			if active.has(key):
				active[key].queue_free()
				active.erase(key)
	previous = Vector2i(999,999)

func decorate() -> void:
	var g := Craft.new()
	for i in range(-33,-13,2):
		var p := Land.at(Vector2(i,-4))
		g.beam(p-Vector3.UP*0.21,p+Vector3.UP*rng.randf_range(1.06,1.29),0.14,Craft.BEAM)
		for h in [0.38,0.86]: g.beam(p+Vector3.UP*h,Land.at(Vector2(i+2,-4))+Vector3.UP*h,0.11,Craft.LOG)
	g.banner(Land.at(Vector2(-5.4,2.8)),Craft.WINE)
	for p in [Vector2(3.2,-4),Vector2(-4.15,10.07),Vector2(4.15,12.9),Vector2(-3,-13)]:
		var origin := Land.at(p)
		var shade: Vector3 = origin+Vector3(-0.52*signf(p.x),2.31,0)
		g.beam(origin-Vector3.UP*0.1,origin+Vector3.UP*3,0.13,Craft.OAK)
		g.beam(origin+Vector3.UP*2.82,shade+Vector3.UP*0.51,0.115,Craft.BEAM)
		g.beam(shade,shade+Vector3.UP*0.51,0.035,Craft.DARK)
		g.pole(shade+Vector3.UP*0.24,0.31,0.04,0.24,Craft.DARK,4)
		g.pole(shade-Vector3.UP*0.19,0.18,0.22,0.07,Craft.DARK,4)
		var bulb := Geometry.new()
		bulb.pole(shade,0.151,0.151,0.34,Craft.GOLD,4)
		var glow := StandardMaterial3D.new()
		glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		glow.albedo_color = Color("ffe099")
		bulb.spawn(self).material_override = glow
		var lamp := OmniLight3D.new()
		add_child(lamp)
		lamp.position = shade
		lamp.light_color = Color("ffae57")
		lamp.omni_range = 7
		lamp.visible = false
		lamps.append(lamp)
	g.spawn(self)

func sync(buildings: Array) -> void:
	if buildings.size()<structures.size():
		# Stable simulation IDs survive removal. Discard all linked visual effects together.
		for model in structures.values(): model.queue_free()
		structures.clear()
		wheels.clear()
		embers.hearths.clear()
		clearings.clear()
		refresh()
	fauna.buildings = buildings
	if buildings.size()!=structures.size(): ground.set_buildings(buildings)
	for b in buildings:
		var stage := 2 if b.progress>=1 else (1 if b.progress>=0.42 else 0)
		if not structures.has(b.id): clear_site(b)
		if structures.has(b.id):
			if structures[b.id].get_meta("stage")==stage: continue
			structures[b.id].queue_free()
		var node := MeshInstance3D.new()
		node.mesh = Craft.new().model(b.kind,b.id,stage)
		node.set_meta("stage",stage)
		structures[b.id] = node
		add_child(node)
		node.position = Land.at(b.pos)
		node.rotation.y = b.yaw
		if b.kind=="bridge": node.position.y = 0
		if b.kind=="road": node.visible = false
		if stage==2 and b.kind in ["house","hall","store","wood","saw","barn","oven","farm","inn"]:
			embers.connect_hearth(node,b)
			var proxy := MeshInstance3D.new()
			var batch := Craft.new()
			Craft.TIMBER_HOUSE.new(batch,b.kind,b.id).silhouette()
			proxy.mesh = batch.mesh()
			node.add_child(proxy)
			# One coarse, opaque silhouette casts the roof and wall shadows across both LODs.
			var shadow := MeshInstance3D.new()
			shadow.mesh = proxy.mesh
			shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
			shadow.material_override = shadow_material
			node.add_child(shadow)
			node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			proxy.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			node.visibility_range_end = 24.0+tier*10
			proxy.visibility_range_begin = node.visibility_range_end
			node.set_meta("proxy",proxy)
		if b.kind=="mill" and stage==2:
			var wheel := MeshInstance3D.new()
			wheel.mesh = Craft.new().sails()
			node.add_child(wheel)
			wheel.position = Vector3(0,6.24,2.79)
			wheel.rotation.z = 0.49
			wheel.set_meta("mill",b)
			wheel.set_meta("rpm",0.058)
			wheels.append(wheel)

func refresh() -> void:
	for batch in active.values(): batch.queue_free()
	active.clear()
	previous = Vector2i(999,999)
	for node in structures.values():
		if node.has_meta("proxy"):
			node.visibility_range_end = 24.0+tier*10
			node.get_meta("proxy").visibility_range_begin = node.visibility_range_end

func animate(dt: float) -> void:
	embers.update(dt,tier,day_factor)
	for wheel in wheels:
		var target := 0.29 if wheel.get_meta("mill").worker>=0 else 0.058
		var rate := lerpf(wheel.get_meta("rpm"),target,1.0-exp(-dt*0.79))
		wheel.set_meta("rpm",rate)
		wheel.rotation.z += dt*rate*(1.0+0.083*sin(embers.phase*0.67))
