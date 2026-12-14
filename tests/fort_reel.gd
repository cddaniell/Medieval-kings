extends SceneTree
## Film paid orders, the march of twelve villagers and the actual settlement.
const Castle := preload("res://systems/simulation/citadel.gd")
var game: Node
var quick := false
var folder := "/tmp/km04/"
var sim: Settlement
var camera: ViewRig
var ui: Hud

func _init() -> void:
	call_deferred("run")

func aim(eye: Vector3,at: Vector3) -> void:
	camera.position = eye
	camera.look_at(at)
	game.valley.contacts.update(game.hero,game.crowd,game.valley.fauna.flock,eye)
	for c in game.crowd: c.frame_visibility(eye,at,false)

func run() -> void:
	quick = OS.get_cmdline_user_args().has("quick")
	if quick: folder = "/tmp/km04-preview/"
	DirAccess.make_dir_recursive_absolute(folder)
	root.size = Vector2i(1280,720) if quick else Vector2i(960,540)
	game = load("res://scenes/main/main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.start(Castle.ready().s)
	sim = game.sim
	ui = game.ui
	camera = game.camera
	camera.overhead = true
	camera.focus = Vector2(-4,4)
	game.change("walls")
	var w: Dictionary = sim.s.council
	for i in 480:
		if i==145:
			game.change("")
			ui.council.size = 12
			game.act("provinces")
		if i==155: game.act("map/gather")
		if i==165: game.act("map/attack")
		if i==175:
			game.act("map/attack")
			assert(w.war)
			game.change("")
			camera.focus = Vector2(34,-14)
			for step in 450:
				if sim.s.people[w.army[0]].pos.x>31 and w.war.stage==1: break
				sim.tick(0.2)
			assert(w.war.stage==1)
		if i==271:
			for step in 400:
				if w.war.stage==2: break
				sim.tick(0.2)
			camera.focus = Vector2(56,-14)
			assert(w.war.stage==2)
		if i==295: ui.speed = 10
		if i==345:
			game.change("provinces")
			for step in 300:
				if w.war.stage==4: break
				sim.tick(0.2)
			assert(w.war.stage==4)
		if i in [376,388]: game.act("map/settle")
		if i==421:
			game.act("map/six")
			game.act("map/six")
			game.act("map/six")
			game.change("")
			ui.speed = 1
			camera.focus = Vector2.ZERO
		ui.visible = i<80 or i>=145 and i<175 or i>=345 and i<421
		game._process(1.0/30)
		ui.note_timer = 0
		if i==80: game.fort.cancel()
		if i<80:
			var index := mini(7,i/10)
			var line: Array = Castle.LINES[index]
			var stage := (i%10+1)/10.0
			var plan := Castle.plan(line)
			var end: Vector2 = plan.a.lerp(plan.b,0.72+stage*0.28)
			game.valley.view_height = 93
			aim(Vector3(54-0.2*i,89,89),Vector3(-3,0,12))
			game.fort.anchor = plan.a
			game.fort.selection = plan.type
			game.fort.tier = plan.tier
			game.fort.bend = plan.bend
			game.fort.aim(game,camera.unproject_position(Land.at(end)))
			if i%10==9:
				var error := Settlement.Walls.place(sim,plan)
				assert(not error,error)
				game.preview.visible = false
		elif i<145:
			var u := (i-82)/63.0
			game.preview.visible = false
			aim(Vector3(-10+u*14,8.4-u*2,64-u*9),Vector3(-5,6,41))
		elif i>=175 and i<271:
			var u := (i-175)/96.0
			aim(Vector3(36+u*9,3.7-u*0.9,-6.9-u*1.2),Vector3(31+u*9,1.52,-14))
		elif i>=271 and i<345:
			var u := (i-271)/74.0
			aim(Vector3(53.5+u*7.1,4.6-u*1.6,-6.85),Vector3(57,1.78,-14))
		elif i>=421:
			var u := (i-421)/59.0
			aim(Vector3(-63+u*29,79-u*13,91),Vector3(-5,1,5))
		if quick and i not in [4,17,53,75,94,139,168,190,238,265,297,342,368,398,432,479]: continue
		await RenderingServer.frame_post_draw
		assert(root.get_texture().get_image().save_jpg(folder+"%04d.jpg"%i,0.97)==OK)
		if i%60==0 or quick: print(i)
	game.sound.silence()
	await create_timer(0.36).timeout
	game.queue_free()
	await create_timer(0.32).timeout
	quit()
