extends Node3D
## Visual proxies of the capped local guard. The expedition owns the result.
var envoys: Array[Traveler] = []
var pennant: MeshInstance3D
var banner_state := -1
var market_level := -1
var wares: MeshInstance3D
var near_bridge: Node3D
var last_level := -1

func _ready() -> void:
	near_bridge = Node3D.new()
	add_child(near_bridge)
	for i in 6:
		var actor := Traveler.new(3+i)
		actor.dress(2)
		envoys.append(actor)
		near_bridge.add_child(actor)
		actor.visible = false
	var g := Craft.new()
	for start in [Vector2(50,-18.1),Vector2(51,-10),Vector2(68,-18.1)]:
		for i in 4:
			var a := Land.at(start+Vector2(i*2,0))
			var b := Land.at(start+Vector2((i+1)*2,0))
			g.beam(a-Vector3.UP*0.2,a+Vector3.UP*1.16,0.12,Craft.OAK)
			for dy in [0.38,0.88]: g.beam(a+Vector3.UP*dy,b+Vector3.UP*dy,0.1,Craft.LOG)
		var end := Land.at(start+Vector2(8,0))
		g.beam(end-Vector3.UP*0.2,end+Vector3.UP*1.16,0.12,Craft.OAK)
	g.spawn(near_bridge)

func reset() -> void:
	banner_state = -1
	market_level = -1
	for actor in envoys: actor.visible = false
	near_bridge.visible = false

func update(s: Dictionary,focus: Vector2,dt: float,valley: Valley,clock: float) -> void:
	near_bridge.visible = s.has("council") and focus.distance_to(Vector2(50,-14))<135
	if valley.structures.has(7):
		var tier := mini(5,ceili(s.stock["pão"]/20.0))
		if tier!=market_level or not is_instance_valid(wares):
			market_level = tier
			if is_instance_valid(wares): wares.queue_free()
			if tier:
				var bread := Craft.new()
				for i in tier: bread.basket(Vector3(i*0.734-1.47,0.9,1.12),0.344,Color("d99846"),i)
				wares = bread.spawn(valley.structures[7])
	if not near_bridge.visible: return
	var w: Dictionary = s.council
	var r: Dictionary = w.regions[0]
	var flag := 2 if r.control==-1 else int(Settlement.Charter.passage(r))
	if banner_state!=flag:
		if is_instance_valid(pennant): pennant.queue_free()
		banner_state = flag
		var g := Craft.new()
		g.banner(Land.at(Vector2(48,-16.4)),[Color("3a5777"),Color("577342"),Craft.WINE][flag])
		pennant = g.spawn(near_bridge)
	var a: Dictionary = w.war
	var active: bool = a and a.stage<6 and a.stage!=4
	var n := mini(envoys.size(),a.enemy if active else (3 if flag==1 else 2))
	var time := clampf(a.time/a.duration,0,1) if active and a.stage==1 else 1.0
	var x := lerpf(63.0,2.0 if active and a.incoming else 58.0,time)
	if active and a.stage==0: x = 63
	if active and a.stage==3 and not a.incoming:
		x -= 0.63*sin(a.time*PI*2.0)+clampf(a.score*0.02,-0.6,0.6)*-1
	for i in envoys.size():
		var actor := envoys[i]
		if i>=n:
			actor.visible = false
			continue
		var at := Vector2(x+1.28*floori(i/3.0),-15.15+1.15*(i%3))
		if active and n>=4 and not a.incoming:
			at = Vector2(x+0.82,-14) if i==0 else Vector2(x+2.91+1.21*floori((i-1)/3.0),-15.19+1.19*((i-1)%3))
		actor.standard(active and i==0)
		actor.dress(1 if not active and flag==2 else 2)
		if active and a.incoming: at.y += 17.0*smoothstep(0.96,1.0,time)
		if not active: at = Vector2(58+4*i+1.7*sin(clock*0.57+i*3.1),-16.3+0.39*cos(clock*0.7+i))
		var prev := Vector2(actor.position.x,actor.position.z)
		if not actor.visible or prev.distance_to(at)>9: prev = at
		actor.visible = true
		var here := prev.move_toward(at,dt*2.7)
		actor.position = Land.floor_at(here,[Land.CROSSING])
		actor.face_other = int(active and a.stage in [2,3])
		actor.walk((here-prev)/maxf(dt,0.001),dt,not Land.deck(here,[Land.CROSSING]))
