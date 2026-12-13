class_name Valley
extends Node3D

var rng := RandomNumberGenerator.new()
var chunks := {}
var active := {}
var flora := []
var distant := []
var clearings := {}
var trunks := {}
var structures := {}
var wheels := []
var lamps: Array[OmniLight3D] = []
var clouds: MeshInstance3D
var light := DirectionalLight3D.new()
var env := Environment.new()
var grass := true
var previous := Vector2i(999,999)
var water: MeshInstance3D
const CELL := 50
const LEAVES := [Color("5b773b"),Color("8b9a42"),Color("3d632f"),Color("b2ae48")]

func _ready() -> void:
	rng.seed = 1367
	lighting()
	terrain()
	surroundings()
	vegetation()
	decorate()
	stream(Vector2.ZERO)

func lighting() -> void:
	add_child(light)
	light.light_color = Color("ffebc0")
	light.shadow_enabled = true
	light.directional_shadow_max_distance = 68
	light.directional_shadow_blend_splits = true
	light.shadow_normal_bias = 1.0
	var environment := WorldEnvironment.new()
	environment.environment = env
	add_child(environment)
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	var sky := ProceduralSkyMaterial.new()
	sky.sky_top_color = Color("3974ad")
	sky.sky_horizon_color = Color("ffeed2")
	sky.sky_curve = 0.16
	sky.ground_horizon_color = sky.sky_horizon_color
	env.sky.sky_material = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("cbd9f7")
	env.fog_enabled = true
	env.fog_density = 0.0032
	env.fog_sky_affect = 0.25
	env.fog_light_color = Color("dfebdc")
	sun(9)

func sun(hour: float) -> void:
	var phase := (hour-6)*PI/12
	var intensity := smoothstep(-0.22,0.35,sin(phase))
	light.rotation = Vector3(-maxf(0.1,sin(phase)*1.0),-1.0+phase*0.62,0)
	for lamp in lamps:
		lamp.visible = intensity<0.74
		lamp.light_energy = 2.2*(1-intensity)
	light.light_energy = 0.64*intensity
	light.light_color = Color("ff9760").lerp(Color("fff1d7"),smoothstep(0,0.8,sin(phase)))
	env.ambient_light_energy = lerpf(0.24,0.47,intensity)
	env.background_energy_multiplier = lerpf(0.06,0.85,intensity)
	env.fog_light_energy = lerpf(0.14,0.76,intensity)

func terrain() -> void:
	var g := Geometry.new()
	var xs := []
	for i in range(-500,501):
		if i%5==0 or i in [30,32,33,34,35,41,42,43,44,46] or abs(i)<55: xs.append(i)
	var zs := []
	for i in range(-500,501):
		if i%5==0 or abs(i)<55: zs.append(i)
	for i in xs.size()-1:
		for j in zs.size()-1:
			var p := Vector2(xs[i],zs[j])
			var green := Color("94a64f").lerp(Color("708343"),0.45+0.25*sin(p.x*0.25)+0.24*cos(p.y*0.34))
			if absf(p.x-38)<6: green = Color("af9a67")
			if Land.field(p): green = Color("c49947")
			var c := green.darkened(rng.randf()*0.055)
			g.quad(Land.at(p),Land.at(Vector2(xs[i],zs[j+1])),Land.at(Vector2(xs[i+1],zs[j+1])),Land.at(Vector2(xs[i+1],zs[j])),c)
	g.spawn(self).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var river := Geometry.new()
	for z in range(-500,500,2):
		river.quad(Vector3(32,-0.71,z),Vector3(32,-0.71,z+2),Vector3(44,-0.71,z+2),Vector3(44,-0.71,z),Color("408e95").lightened(rng.randf()*0.08))
		for k in 3:
			river.box(Vector3(rng.randf_range(33,43),-0.68,z+rng.randf()),Vector3(rng.randf_range(0.15,1.6),0.008,0.045),Color("acdcd5"))
	water = river.spawn(self)
	var roads := Geometry.new()
	for i in range(-100,100):
		var a := Vector2(Land.path_x(i),i)
		var b := Vector2(Land.path_x(i+1),i+1)
		strip(roads,a,b,Vector2.RIGHT,1.94)
		if i>=-6 and (i<30 or i>=46): strip(roads,Vector2(i,-14),Vector2(i+1,-14),Vector2.UP,1.49)
	roads.spawn(self).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func strip(g: Geometry, a: Vector2,b: Vector2,dir: Vector2,w: float) -> void:
	var col := Color("b89567").darkened(0.03*rng.randf())
	var offset := Vector3.UP*0.047
	g.quad(Land.at(a-dir*w)+offset,Land.at(b-dir*w)+offset,Land.at(b+dir*w)+offset,Land.at(a+dir*w)+offset,col)
	for side in [-1,1]:
		var track: Vector2 = dir*side*0.81
		g.quad(Land.at(a+track)+offset*1.2,Land.at(b+track)+offset*1.2,Land.at(b+track+dir*0.16)+offset*1.2,Land.at(a+track+dir*0.16)+offset*1.2,col.darkened(0.09))
		for k in 5:
			var p: Vector2 = a.lerp(b,rng.randf())+dir*side*(w+rng.randf_range(-0.55,0.35))
			g.pole(Land.at(p)+offset,0.08+rng.randf()*0.24,0.22,0.026,col,5)

func surroundings() -> void:
	var mountains := Geometry.new()
	var mist := Geometry.new()
	for i in 88:
		var a := TAU*i/88
		var p := Vector3(cos(a),0,sin(a))
		var h := rng.randf_range(70,188)
		mountains.pole(p*655,170,0,2*h,Color("647886"),8)
		mountains.pole(p*655+Vector3.UP*h*0.8,49,0,h*0.49,Color("e9ebde"),8)
		if i%3==0: continue
		var center := p*rng.randf_range(170,420)+Vector3.UP*rng.randf_range(32,94)
		for j in 4:
			mist.rock(center+Vector3(j*11,0,j*4),Vector3(48,rng.randf_range(7,19),22),Color("fff9ed"))
	mountains.spawn(self).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	clouds = mist.spawn(self)
	clouds.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func tree(i: int) -> ArrayMesh:
	var g := Geometry.new()
	g.pole(Vector3(0,1.84,0),0.35,0.14,4.5,Color("60442f"),7)
	if i==4:
		for j in 4: g.pole(Vector3.UP*(3.4+j*1.46),2.22-j*0.36,0,4.6,Color("2d523d").lightened(0.04*j),8)
	else:
		for j in 7:
			var p := Vector3(cos(j*2.4)*1.45,4.2+j*0.39,sin(j*2.4)*1.45)
			g.beam(Vector3.UP*2.24,p,0.22,Color("694832"))
			g.rock(p,Vector3(3.94,3.2,3.8),LEAVES[i].lightened(0.018*j),j)
	return g.mesh()

func vegetation() -> void:
	for i in 5:
		flora.append(tree(i))
		var shape := Geometry.new()
		shape.pole(Vector3.UP*2,0.35,0.15,4,Color("60442f"),5)
		if i==4: shape.pole(Vector3.UP*5,2.44,0,8,Color("335740"),6)
		else: shape.rock(Vector3.UP*5,Vector3(6,6,6),LEAVES[i])
		distant.append(shape.mesh())
	var blades := Geometry.new()
	for j in 11:
		var p := Vector3(rng.randf(),0,rng.randf())
		blades.tri(p,p+Vector3(0.09,0,0.04),p+Vector3(0.14,0.12+rng.randf()*0.24,-0.05),Color("adb842").darkened(rng.randf()*0.25))
	flora.append(blades.mesh())
	var wheat := Geometry.new()
	for j in 9:
		var p := Vector3(j%3*0.32,0,rng.randf())
		wheat.tri(p,p+Vector3(0.13,0,0.1),p+Vector3(0.2,1.1+rng.randf()*0.36,0.1),Color("ffcb54"))
	flora.append(wheat.mesh())
	for i in 16000:
		var p := Vector2(rng.randf_range(-498,498),rng.randf_range(-498,498))
		if absf(p.x-38)<9 or Land.road(p) or Land.field(p) or p.length()<34: continue
		if sin(p.x*0.07)+cos(p.y*0.075)<0.25 and rng.randf()>0.13: continue
		plant(p,4 if rng.randf()<0.66 else rng.randi_range(0,3),rng.randf_range(0.76,1.62))
	for v in [Vector2(-10,2),Vector2(12,3),Vector2(13,-10),Vector2(-12,-10),Vector2(-20,17),Vector2(-11,24),Vector2(17,22),Vector2(3,-24),Vector2(9,-29),Vector2(-16,-30)]:
		plant(v,rng.randi_range(0,3),1.25)
	for i in 6800:
		var p := Vector2(rng.randf_range(-52,52),rng.randf_range(-52,52))
		if Land.road(p) or Land.field(p) or Land.water(p): continue
		plant(p,5,rng.randf_range(0.65,1.3))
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
			var points: Array = []
			for transform3d: Transform3D in chunks[key][id]:
				var spot := Vector2(transform3d.origin.x,transform3d.origin.z)
				if not cleared(spot,key): points.append(transform3d)
			if points.is_empty(): continue
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = flora[id]
			mm.instance_count = points.size()
			for j in points.size(): mm.set_instance_transform(j,points[j])
			var node := MultiMeshInstance3D.new()
			node.multimesh = mm
			if id>=5: node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			batch.add_child(node)
			if id<5:
				node.visibility_range_end = 103
				var far_node := MultiMeshInstance3D.new()
				var far_batch := MultiMesh.new()
				far_batch.transform_format = MultiMesh.TRANSFORM_3D
				far_batch.mesh = distant[id]
				far_batch.instance_count = mm.instance_count
				for j in points.size(): far_batch.set_instance_transform(j,points[j])
				far_node.multimesh = far_batch
				far_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				far_node.visibility_range_begin = 103
				batch.add_child(far_node)

func cleared(p: Vector2,key: Vector2i) -> bool:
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
	for i in 600:
		var p := Vector2(rng.randf_range(-23,23),rng.randf_range(-30,28))
		if Land.road(p) or Land.field(p): continue
		var col := [Color("fffbd2"),Color("ea613b"),Color("ffcb33"),Color("b895d2")][i%4] as Color
		for k in 3:
			var a := Land.at(p)+Vector3(rng.randf()*0.5,0,rng.randf()*0.5)
			g.beam(a,a+Vector3.UP*0.27,0.024,Color("56772f"))
			g.pole(a+Vector3.UP*0.28,0.04,0.085,0.074,col,5)
	g.banner(Land.at(Vector2(-1.55,3)),Craft.WINE)
	for p in [Vector2(3.2,-4),Vector2(-1,8),Vector2(3.5,13),Vector2(-3,-13)]:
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
		if b.kind=="mill" and stage==2:
			var wheel := MeshInstance3D.new()
			wheel.mesh = Craft.new().sails()
			node.add_child(wheel)
			wheel.position = Vector3(0,6.24,2.45)
			wheels.append(wheel)

func animate(dt: float) -> void:
	for wheel in wheels: wheel.rotation.z += dt*0.24
	clouds.position.x = 12*sin(Time.get_ticks_msec()*0.00006)
	water.position.z = sin(Time.get_ticks_msec()*0.001)*0.22
