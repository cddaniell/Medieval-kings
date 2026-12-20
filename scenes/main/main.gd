extends Node3D
const Rider := preload("res://scenes/player/rider.gd")
var duel := preload("res://scenes/player/duel.gd").new()
var closing := false
var started := Time.get_ticks_msec()
var fort := preload("res://scenes/world/fortifications.gd").new()
var valley := Valley.new()
var delegation := preload("res://scenes/world/delegation.gd").new()
var camera := ViewRig.new()
var sim := Settlement.new()
var sound := Soundscape.new()
var hero := Traveler.new()
var ui := Hud.new()
var profile := Profile.new()
var crowd: Array[Traveler] = []
var preview := MeshInstance3D.new()
var tint := StandardMaterial3D.new()
var target := Vector2.ZERO
var angle := 0.0
var accumulator := 0.0
var auto_timer := 0.0
var auto_index := 0
var gate_id := -1
var near_id := -1
var neighbor := -1
var clock := 0.0
var dragging := false
var capture_frame := -10
var rotation_time := 0.0

func _ready() -> void:
	get_tree().auto_accept_quit = false
	add_child(valley)
	add_child(fort)
	ui.fort = fort
	add_child(delegation)
	add_child(camera)
	camera.landscape = valley
	add_child(hero)
	add_child(sound)
	add_child(preview)
	tint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	tint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	tint.cull_mode = BaseMaterial3D.CULL_DISABLED
	preview.material_override = tint
	preview.visible = false
	var layer := CanvasLayer.new()
	add_child(layer)
	layer.add_child(ui)
	add_child(duel)
	ui.prefs = profile.values
	ui.bindings = camera.bindings
	profile.apply(valley)
	bind_sim()
	ui.has_save = Archive.latest()!=""
	change("title")
	camera.title(0)
	profile.startup_ms = Time.get_ticks_msec()-started

func bind_sim() -> void:
	ui.sim = sim
	sim.message.connect(ui.toast)
	sim.message.connect(func(_note: String) -> void: sound.bell())
	sim.changed.connect(sync)
	sync()

func sync() -> void:
	fort.sync_walls(valley,sim.s)
	valley.fauna.wall_cells = sim.routes.walls
	valley.sync(sim.sites())
	while crowd.size()<sim.s.people.size():
		var c := Traveler.new(crowd.size())
		crowd.append(c)
		add_child(c)
		c.position = Land.at(sim.s.people[crowd.size()-1].pos)
		c.last_pose = sim.s.people[crowd.size()-1].pos

func start(data: Dictionary = {}) -> void:
	delegation.reset()
	for model in valley.structures.values(): model.queue_free()
	valley.structures.clear()
	valley.clearings.clear()
	valley.wall_clearings.clear()
	fort.reset()
	for sector in valley.active.values(): sector.queue_free()
	valley.active.clear()
	valley.wheels.clear()
	valley.embers.hearths.clear()
	for c in crowd: c.queue_free()
	crowd.clear()
	sim = Settlement.new(data)
	bind_sim()
	ui.council = Hud.Council.new()
	ui.tracking = -1
	ui.playing = true
	ui.person = 0
	ui.selection = -1
	ui.speed = 1
	camera.overhead = false
	camera.jump = 0
	camera.altitude = 30.0
	camera.distance = 3.88
	camera.pitch = 0.065
	camera.tilt = 1.05
	neighbor = -1
	near_id = -1
	gate_id = -1
	ui.hint = ""
	ui.debug = ""
	camera.velocity = Vector2.ZERO
	hero.reset_motion(sim.s.yaw)
	camera.vy = 0
	camera.move(sim,hero,0,false)
	camera.follow(sim,hero,0,true)
	accumulator = 0
	auto_timer = 0
	auto_index = Archive.next_auto("demo_" if sim.s.get("demo",false) else "")
	change("")
	ui.toast("Vale do Trigo   •   Dia %d"%sim.s.day)

func change(page: String) -> void:
	ui.listening = -1
	if ui.screen=="walls": fort.cancel()
	ui.screen = page
	ui.buttons.clear()
	ui.hide_interface = false
	ui.page = 0
	ui.job_page = 0
	dragging = false
	if page in ["council","provinces"]:
		sim.open_council(ui.level)
		if page=="provinces" and sim.s.council.war: ui.council.id = sim.s.council.war.id
		ui.council.confirm = ""
		ui.council.feedback = ""
	if page=="title":
		Rider.ride(valley.fauna,3,null,0.0)
		Rider.ride(valley.fauna,11,null,0.0)
		delegation.reset()
		ui.playing = false
		ui.has_save = Archive.latest()!=""
		hero.visible = false
		ui.note_timer = 0
	if page=="load":
		ui.slots.clear()
		for key in ["manual","rapido","auto","auto2"]:
			var slot: String = ("demo_" if ui.load_demo else "")+key
			var info := Archive.resolve(slot)
			var data: Dictionary = info.data
			var label: String = {"rapido":"Rápido","auto":"Automático I","auto2":"Automático II","manual":"Manual"}[key]
			if info.suffix: label += " (cópia)"
			ui.slots[slot] = "" if data.is_empty() else "%s    •    Vale do Trigo    •    Dia %d    •    %d moradores    •    %d min"%[label,data.day,data.people.size(),data.played/60.0]
	if page=="build":
		if not camera.overhead and sim.s.player.distance_to(Vector2(1,11))<4: camera.focus = Vector2(-11,6)
		camera.overhead = true
		plan("house")
	if page=="walls":
		ui.tracking = -1
		camera.overhead = true
		if not sim.s.has("council"): sim.open_council(ui.level)
	preview.visible = page=="build"
	ui.aerial = camera.overhead
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if page=="" and not camera.overhead else Input.MOUSE_MODE_VISIBLE
	if Input.mouse_mode==Input.MOUSE_MODE_CAPTURED: capture_frame = Engine.get_process_frames()

func plan(kind: String) -> void:
	ui.kind = kind
	angle = 0
	preview.mesh = Craft.new().model(kind,0)
	update_plan(get_viewport().get_mouse_position())

func update_plan(point: Vector2) -> void:
	target = camera.cursor(point)
	if ui.kind=="bridge" and absf(target.x-Land.RIVER)<10:
		target.x = Land.RIVER
		target.y = roundf(target.y)
	preview.position = Land.at(target)
	preview.rotation.y = angle
	if ui.kind=="bridge": preview.position.y = 0
	ui.slope = 0.0
	for d in [Vector2.UP,Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT]:
		ui.slope = maxf(ui.slope,absf(Land.height(target+d*float(Catalog.ITEMS[ui.kind][1]))-Land.height(target)))
	ui.reason = sim.validate(ui.kind,target,angle)
	tint.albedo_color = Color("70c37f73") if ui.reason=="" else Color("e9756388")
	ui.footprint.clear()
	for i in 49:
		var a := angle+TAU*i/48
		var delta := Vector2(sin(a),cos(a))*float(Catalog.ITEMS[ui.kind][1])
		if ui.kind in ["road","bridge"]:
			var extent := Vector2(9,1.8) if ui.kind=="bridge" else Vector2(1.2,2.5)
			delta = Vector2(1 if i<12 or i>=36 else -1,1 if i<24 or i>=48 else -1)*extent
			delta = delta.rotated(-angle)
		ui.footprint.append(camera.unproject_position(Land.at(target+delta)))

func save(slot: String) -> void:
	var t := Time.get_ticks_msec()
	if sim.s.get("demo",false) and slot in ["auto","auto2","rapido","manual"]: slot = "demo_"+slot
	var ok := Archive.save(slot,sim.s)
	profile.save_ms = Time.get_ticks_msec()-t
	ui.toast("Partida salva   •   Dia %d"%sim.s.day if ok else "Não foi possível salvar.")

func restore(slot: String) -> void:
	var t := Time.get_ticks_msec()
	var info := Archive.resolve(slot)
	var data: Dictionary = info.data
	if data.is_empty():
		ui.toast("Partida inválida ou ausente.")
		return
	start(data)
	if info.suffix: ui.toast("Partida recuperada da cópia "+info.suffix)
	profile.load_ms = Time.get_ticks_msec()-t

func act(action: String) -> void:
	var value := action.get_slice("/",1)
	var result := ""
	match action.get_slice("/",0):
		"map": ui.atlas.action(self,value)
		"fort": fort.act(self,value)
		"listen": ui.listening = value.to_int()
		"defaults": result = camera.bindings.store_keys({})
		"level": ui.level = value.to_int()
		"new":
			start()
			sim.open_council(ui.level)
		"d":
			if ui.screen=="council": ui.council.feedback = ui.council.act(self,value)
		"bread_demo":
			var data := Settlement.Food.exercise()
			if data:
				start(data)
				change("bread")
		"remove_ok":
			result = sim.remove_site(ui.selection)
			if not result:
				ui.selection = -1
				change("")
		"follow":
			ui.tracking = value.to_int()
			camera.overhead = true
			change("")
		"citadel":
			var fortress := preload("res://systems/simulation/citadel.gd").village()
			if not fortress:
				ui.toast("Falha ao preparar a cidadela.")
				return
			start(fortress)
			camera.overhead = true
			camera.focus = Vector2(-4,4)
			camera.tilt = 0.78
			camera.altitude = 114
			camera.follow(sim,hero,0,true)
			change("")
			ui.toast("Cidadela   •   %s para abrir o mapa político"%camera.bindings.label(KEY_M))
		"demo":
			var demo := preload("res://systems/simulation/showcase.gd").village()
			if demo.is_empty(): ui.toast("A vila não pôde ser preparada.")
			else:
				demo.demo = true
				start(demo)
		"load":
			ui.load_demo = ui.playing and sim.s.get("demo",false)
			change("load")
		"switch_slots":
			ui.load_demo = not ui.load_demo
			change("load")
		"continue": restore(Archive.latest())
		"restore": restore(value)
		"save": save("manual")
		"quit": close_game()
		"back":
			if ui.screen=="walls" and (fort.anchor!=Vector2.INF or fort.confirm): fort.cancel()
			elif ui.screen in ["keys","visual"]: change("settings")
			elif ui.screen in ["council","provinces"] and ui.council.confirm: ui.council.confirm = ""
			elif ui.screen=="council": change("realm")
			elif ui.screen=="remove": change("inspect")
			elif not ui.playing: change("title")
			elif ui.screen in ["load","confirm","settings","help"]: change("pause")
			else: change("")
		"view":
			camera.overhead = not camera.overhead
			change("")
		"plan": plan(value)
		"flip": ui.page = 1-ui.page
		"person":
			ui.person = value.to_int()
			ui.job_page = 0
		"more": ui.page = (ui.page+1)%ceili(sim.s.people.size()/8.0)
		"jobs": ui.job_page = (ui.job_page+1)%value.to_int()
		"assign":
			result = sim.assign(ui.person,value.to_int())
			ui.job_page = 0
			if not result: result = "Trabalho atualizado."
		"buy","sell":
			result = Ledger.trade(sim.s,value,action.begins_with("buy"))
			if value=="pão": Settlement.Food.update(sim)
			if sim.s.sales==1 and action.begins_with("sell") and result=="Venda concluída.":
				sim.record("Primeira exportação de "+value+".")
		"expand": result = sim.expand()
		"set":
			profile.change(value)
			profile.apply(valley)
		_: change(action)
	if result: ui.toast(result)

func select_world(p: Vector2) -> void:
	if ui.screen=="walls":
		fort.place(self,p)
		return
	if ui.screen=="build":
		update_plan(p)
		var result := sim.construct(ui.kind,target,angle)
		if result: ui.toast(result)
		elif ui.kind!="road":
			ui.selection = sim.s.buildings.size()-1
			change("inspect")
			ui.toast("Materiais reservados. Obra iniciada.")
		return
	if sim.s.has("council"):
		for post in sim.s.council.posts:
			if camera.cursor(p).distance_to(post.pos)<float(Catalog.ITEMS[post.kind][1]):
				ui.council.id = 0
				ui.council.tab = 0
				change("council")
				return
	var best := 85.0
	var found := -1
	for b in sim.s.buildings:
		if b.progress<0: continue
		var midpoint: Vector3 = Land.at(b.pos)+Vector3.UP*(0 if b.kind in ["road","bridge"] else 1.6)
		if camera.is_position_behind(midpoint): continue
		var delta := camera.unproject_position(midpoint).distance_to(p)
		if delta<best:
			found = b.id
			best = delta
	ui.selection = found
	change("inspect" if found>=0 else "")

func _input(event: InputEvent) -> void:
	if duel.active:
		duel.handle(self,event)
		return
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and event.pressed and Input.mouse_mode==Input.MOUSE_MODE_VISIBLE:
		var action := ui.clicked(event.position)
		if action: act(action)
		elif ui.screen=="provinces":
			var i := ui.atlas.region(event.position)
			if i>=0: ui.atlas.action(self,"home" if i==3 else "select"+str(i))
		elif camera.overhead and ui.screen in ["","inspect","build","walls"] and event.position.y>64 and event.position.y<ui.size.y-67:
			if ui.screen=="build" and (event.position.x<310 or (event.position.x>ui.size.x-400 and event.position.y<315)): return
			select_world(event.position)
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if ui.screen=="keys" and ui.listening>=0:
			ui.toast(camera.bindings.remap(Bindings.KEYS[ui.listening],event.keycode))
			ui.listening = -1
			return
		var key: Key = camera.bindings.command(event.keycode)
		if key==KEY_Q and ui.screen=="" and ui.tracking>=0:
			ui.tracking = -1
			return
		if key in [KEY_ESCAPE,KEY_Q] and ui.screen!="title":
			if ui.screen!="": act("back")
			elif key==KEY_ESCAPE: change("pause")
			elif camera.overhead: act("view")
			return
		if not ui.playing: return
		if key==KEY_G and ui.screen=="" and not camera.overhead and camera.jump==0:
			duel.begin(self)
			return
		if key==KEY_F2 and ui.screen=="": ui.hide_interface = not ui.hide_interface
		if key==KEY_F5: save("rapido")
		if key==KEY_F3:
			profile.shown = not profile.shown
			RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(),profile.shown)
		var keys := {KEY_P:"people",KEY_T:"trade",KEY_I:"stock",KEY_K:"realm",KEY_B:"build",KEY_M:"provinces"}
		if keys.has(key) and ui.screen not in ["pause","confirm","settings","load","help","keys","visual"]:
			change("" if ui.screen==keys[key] else keys[key])
			return
		if not ui.screen in ["","inspect","build","walls"]: return
		match key:
			KEY_V,KEY_TAB: act("view")
			KEY_R:
				if ui.screen=="build" and ui.kind!="bridge": angle += PI/12
			KEY_SPACE:
				if camera.jump==0 and not camera.overhead: camera.vy = 6.3
			KEY_E,KEY_F:
				if key==KEY_F and neighbor>=0 and not camera.overhead and ui.screen=="":
					var c: Dictionary = sim.s.people[neighbor]
					ui.toast(c.name+"   •   "+preload("res://systems/population/voices.gd").reply(c,sim.s))
					crowd[neighbor].greeting = 1.8
				elif gate_id>=0 and not camera.overhead:
					ui.toast(Settlement.Walls.toggle(sim,gate_id))
				elif sim.s.player.distance_to(Vector2(64,-14))<12:
					sim.open_council(ui.level)
					ui.council.id = 0
					ui.council.tab = 1
					change("council")
				elif near_id>=0 and not camera.overhead:
					ui.selection = near_id
					camera.overhead = true
					change("inspect")
			KEY_1,KEY_2,KEY_3,KEY_4: ui.speed = [1,2,5,10][key-KEY_1]
	if not ui.screen in ["","build","inspect","walls"]: return
	if event is InputEventMouseButton:
		if event.button_index==MOUSE_BUTTON_RIGHT: dragging = event.pressed
		if event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			var d := 1 if event.button_index==MOUSE_BUTTON_WHEEL_DOWN else -1
			if camera.overhead: camera.altitude = clampf(camera.altitude+d*3,8,190)
			else: camera.distance = clampf(camera.distance+d*0.48,2.6,9)
	if event is InputEventMouseMotion and (not camera.overhead or dragging):
		if Engine.get_process_frames()-capture_frame<2 or event.relative.length()>320: return
		sim.s.yaw -= event.relative.x*0.004
		if camera.overhead: camera.tilt = clampf(camera.tilt+event.relative.y*0.004,0.45,1.47)
		else: camera.pitch = clampf(camera.pitch+event.relative.y*0.003,-0.14,1.08)

# Small visual yield to the founder. The simulation owns destinations and goods.
func clearance(c: Dictionary, dt: float, model: Traveler) -> Vector2:
	var desired := Vector2.ZERO
	if not camera.overhead and hero.visible:
		var right := Vector2(camera.basis.x.x,camera.basis.x.z).normalized()
		var delta: Vector2 = c.pos-sim.s.player
		var lateral := delta.dot(right)
		var depth := delta.dot(right.orthogonal())
		if absf(lateral)<1.18 and depth>-2.83 and depth<camera.distance+1.5:
			var side := signf(lateral) if absf(lateral)>0.12 else (1.0 if c.id%2 else -1.0)
			if model.avoidance.length_squared()>0.04: side = signf(model.avoidance.dot(right))
			var yield_factor := smoothstep(-2.83,-0.49,depth)*(1-smoothstep(camera.distance-0.32,camera.distance+1.5,depth))
			desired = right*(side*1.05-lateral)*yield_factor
			if sim.routes.blocked(c.pos+desired): desired = Vector2.ZERO
	model.avoidance = model.avoidance.lerp(desired,1.0-exp(-dt*9.0))
	return c.pos+model.avoidance

# Only visual neighbours in arm's reach influence this adjustment. Shared
# workplaces and inventories keep their logical coordinates.
func separate(p: Vector2, nearby: Array[Vector2], id: int) -> Vector2:
	for i in nearby.size():
		var offset := p-nearby[i]
		var radius := 0.75 if i==0 else 0.58
		if offset.length_squared()>=radius*radius: continue
		var dir := offset.normalized() if offset.length_squared()>.0001 else Vector2.from_angle(id*2.4)
		var candidate := nearby[i]+dir*radius
		if sim.routes.blocked(candidate) or valley.at_trunk(candidate): continue
		if valley.fauna.blocks_step(p,candidate): continue
		p = candidate
	return p

func villagers(dt: float) -> int:
	var nearby: Array[Vector2] = [sim.s.player]
	var visible_count := 0
	for c in sim.s.people:
		var model := crowd[c.id]
		model.face_other = 0
		model.dress(int(c.task=="levy"))
		model.standard(c.task=="levy" and sim.s.council.army.front()==c.id)
		var spot := clearance(c,dt,model)
		if c.task=="levy" and sim.s.council.army.size()>1:
			var rank: int = sim.s.council.army.find(c.id)
			var spread := Vector2((rank%3)-1,0.9*floori(rank/3.0)-0.7)
			if absf(spot.x-Land.RIVER)<11: spread = Vector2(-floori(rank/2.0)*1.1,0.49*((rank%2)*2-1))
			var war: Dictionary = sim.s.council.war
			if war and war.stage in [2,3,4,5] and not war.incoming:
				model.face_other = -1
				if war.stage==3:
					var press := Vector2(0.53*sin(war.time*TAU+rank*0.36)+0.22,0)
					if not sim.routes.blocked(spot+press): spot += press
			if c.pos!=c.target and absf(spot.x-Land.RIVER)<13 and sim.s.council.army.size()>=6:
				if rank==0: spread = Vector2.ZERO
				else: spread = Vector2(-2.66-floori((rank-1)/2.0)*1.12,0.51*((rank%2)*2-1))
				if war and war.stage==6: spread.x *= -1
			if rank<14 and (c.pos.round()!=c.target.round() or c.target==Catalog.HUB) and not sim.routes.blocked(spot+spread): spot += spread
		var goal := Land.floor_at(spot,sim.routes.bridges)
		var dist := camera.position.distance_to(goal)
		var returning := not model.visible
		model.visible = dist<profile.values.crowd
		if not model.visible: continue
		visible_count += 1
		if returning or model.position.distance_squared_to(goal)>64:
			model.position = goal
			model.last_pose = spot
			model.interval = 0
		# A soft approach to the next waypoint filters the five logical updates/s.
		var limit := clampf(3.0*ui.speed,3.0,14.0)
		var rate := minf(limit,model.position.distance_to(goal)*5.8)
		model.position = model.position.move_toward(goal,rate*dt)
		if not camera.overhead and c.task!="levy" and (spot-sim.s.player).length_squared()<36 and nearby.size()<25:
			var local := separate(Vector2(model.position.x,model.position.z),nearby,c.id)
			model.position = Land.floor_at(local,sim.routes.bridges)
			nearby.append(local)
		model.frame_visibility(camera.position,hero.position,not camera.overhead and hero.visible)
		model.express = dist<12.0
		if dist<120:
			model.task = c.task
			model.trade = sim.s.buildings[c.job].kind if c.job>=0 else ""
			model.carry(c.cargo)
			if c.task=="work" or c.task=="build":
				var delta: Vector2 = sim.s.buildings[c.job].pos-c.pos
				model.rotation.y = lerp_angle(model.rotation.y,atan2(-delta.x,-delta.y),1.0-exp(-dt*6.0))
			model.interval += dt
			if dist<40 or (Engine.get_process_frames()+c.id)%4==0:
				var here := Vector2(model.position.x,model.position.z)
				var velocity := (here-model.last_pose)/maxf(0.0001,model.interval)
				model.walk(velocity.limit_length(5.1),model.interval,not Land.deck(here,sim.routes.bridges))
				model.interval = 0.0
				model.last_pose = here
	return visible_count

func _notification(what: int) -> void:
	if what==NOTIFICATION_WM_CLOSE_REQUEST and is_node_ready(): close_game()

func close_game() -> void:
	if closing: return
	closing = true
	set_process(false)
	set_process_input(false)
	sound.silence()
	await get_tree().create_timer(0.32).timeout
	get_tree().quit()

func _process(delta: float) -> void:
	var dt := minf(0.1,delta)
	if duel.active:
		duel.advance(self,dt)
		return
	clock += dt
	valley.weather.cycle(sim.s,camera,valley,dt)
	valley.animate(dt)
	valley.fauna.founder_xz = sim.s.player if ui.playing else Vector2.INF
	valley.fauna.animate(dt,camera.focus if ui.playing else Vector2.ZERO)
	if sim.s.season!=valley.season:
		valley.season = sim.s.season
		valley.ground.season(sim.s.season)
		valley.grove.season(sim.s.season)
		valley.refresh()
	if ui.screen=="title":
		camera.title(clock)
		valley.stream(Vector2.ZERO)
		valley.sun(9+sin(clock*0.07))
		for c in sim.s.people:
			var model := crowd[c.id]
			var t: float = clock*0.34+c.id*2.5
			var p := Vector2(sin(t*0.6)*1.24,cos(t)*10+1)
			p.x += Land.path_x(p.y)
			model.visible = c.id<7
			model.express = true
			model.face_other = 0
			model.standard(false)
			model.dress(0)
			model.task = "idle"
			model.pack.visible = false
			model.position = Land.at(p)
			model.frame_visibility(camera.position,Vector3.ZERO,false)
			model.walk(Vector2(0.24*cos(t*0.6)-0.98*sin(t)*cos(p.y*0.17),-3.4*sin(t)),dt)
		valley.contacts.update(hero,crowd,valley.fauna.flock,camera.position)
		return
	if not ui.screen in ["","build","inspect","walls"]: return
	var active := delta if delta<2.0 else 0.0
	sim.s.played += active
	auto_timer += active
	if profile.values.auto>0 and auto_timer>=profile.values.auto*60:
		save(["auto","auto2"][auto_index])
		auto_index = 1-auto_index
		auto_timer = 0
	accumulator += minf(active,0.5)*ui.speed
	if accumulator>=0.2:
		while accumulator>=0.2:
			sim.tick(0.2)
			accumulator -= 0.2
		valley.sync(sim.sites())
		valley.sun(sim.s.hour)
	camera.move(sim,hero,dt,true)
	if ui.tracking>=0 and camera.overhead: camera.focus = sim.s.people[ui.tracking].pos
	sound.update(hero.gait.strike,hero.gait.running,sim.routes.on_road(sim.s.player),sim.s.hour)
	camera.follow(sim,hero,dt)
	valley.view_height = maxf(0,camera.position.y-Land.height(camera.focus))
	if ui.tracking>=0:
		var followed: Dictionary = sim.s.people[ui.tracking]
		ui.itinerary.clear()
		ui.following = followed.name+"  •  "+followed.state
		if followed.cargo: ui.following += "  ×"+str(followed.cargo.values()[0])
		if camera.overhead:
			ui.itinerary.append(camera.unproject_position(Land.at(followed.pos)))
			for i in range(followed.step,followed.route.size()):
				var step := Land.floor_at(followed.route[i],sim.routes.bridges)
				if not camera.is_position_behind(step): ui.itinerary.append(camera.unproject_position(step))
	valley.stream(camera.focus)
	if ui.screen=="walls": fort.aim(self,get_viewport().get_mouse_position())
	if ui.screen=="build":
		if camera.bindings.held(KEY_R) and ui.kind!="bridge":
			rotation_time += dt
			if rotation_time>0.25: angle += dt*1.8
		else: rotation_time = 0.0
		update_plan(get_viewport().get_mouse_position())
	neighbor = -1
	near_id = -1
	ui.hint = ""
	var nearest := 2.45
	for b in sim.s.buildings:
		if b.progress<0: continue
		var d: float = sim.s.player.distance_to(b.pos)-Catalog.ITEMS[b.kind][1]
		if d<nearest:
			near_id = b.id
			nearest = d
			ui.hint = camera.bindings.label(KEY_E)+"    Inspecionar   •   "+Catalog.ITEMS[b.kind][0]
	if sim.s.player.distance_to(Vector2(64,-14))<12: ui.hint = camera.bindings.label(KEY_E)+"    Audiência no Passo dos Amieiros"
	gate_id = -1
	var walls: Array = sim.s.get("ramparts",[])
	for i in walls.size():
		if walls[i].type!=2: continue
		if sim.s.player.distance_to(Settlement.Walls.point(walls[i],0.5))<4.5:
			gate_id = i
			ui.hint = camera.bindings.label(KEY_E)+("    Abrir portão" if walls[i].get("closed",false) else "    Fechar portão")
			break
	delegation.update(sim.s,camera.focus,dt,valley,clock)
	var count := villagers(dt)
	if not camera.overhead and ui.screen=="":
		var nearest_sq := 2.75*2.75
		for actor in crowd:
			if not actor.visible or not actor.body.visible: continue
			var gap := hero.position.distance_squared_to(actor.position)
			if gap<nearest_sq:
				neighbor = actor.identity
				nearest_sq = gap
		if neighbor>=0:
			ui.hint = camera.bindings.label(KEY_F)+"    Conversar com "+sim.s.people[neighbor].name
	var council: Dictionary = sim.s.get("council",{})
	var captain: Traveler = crowd[council.army[0]] if council and council.army.size()>=6 else null
	Rider.ride(valley.fauna,3,captain,dt)
	var enemy: Traveler
	if council and council.war and council.war.stage in [1,2,3] and council.war.enemy>=4 and delegation.near_bridge.visible:
		enemy = delegation.envoys[0]
	Rider.ride(valley.fauna,11,enemy,dt)
	valley.contacts.update(hero,crowd,valley.fauna.flock,camera.position)
	ui.debug = profile.report(sim,count,valley.active.size(),get_viewport()) if profile.shown else ""
