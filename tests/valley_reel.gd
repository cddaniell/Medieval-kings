extends SceneTree
## Captures at fixed 30 Hz. Camera is a dolly, bodies use the actual game scripts.
var game: Node
var out := "/tmp/km03-reel/"
func _init() -> void:
	call_deferred("run")

func press(key: Key,on: bool) -> void:
	var event := InputEventKey.new()
	event.keycode = key
	event.pressed = on
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func run() -> void:
	DirAccess.make_dir_recursive_absolute(out)
	root.size = Vector2i(960,540)
	game = load("res://scenes/main/main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.act("new")
	game.ui.visible = false
	var cow: Dictionary = game.valley.fauna.flock[12]
	assert(cow.species=="Cow")
	for i in 432:
		if i==105:
			game.sim.s.player = Vector2(17,17)
			game.camera.move(game.sim,game.hero,0.0,false)
		if i==113: press(KEY_W,true)
		if i==163: press(KEY_SHIFT,true)
		if i==249:
			press(KEY_W,false)
			press(KEY_SHIFT,false)
		if i==309:
			game.act("new")
			game.ui.visible = false
			game.act("council")
			game.act("d/gather")
			game.act("d/attack")
			game.act("d/attack")
			game.change("")
			var w: Dictionary = game.sim.s.council
			for j in 400:
				if game.sim.s.people[w.army[0]].pos.x>29: break
				game.sim.tick(0.2)
			assert(w.war.stage==1)
			game.camera.focus = Vector2(38,-14)
			game.camera.overhead = true
		game._process(1.0/30)
		var focus: Vector3 = game.hero.position
		var eye: Vector3
		if i<105:
			focus = cow.model.position+Vector3.UP*1.02
			var v := Vector3(1.36+0.8*sin(i*0.025),0.41,3.42).rotated(Vector3.UP,-cow.angle)
			eye = focus+v
		elif i<309:
			eye = focus+Vector3(-3.42,1.25,0.68).lerp(Vector3(-3.42,1.31,-1.26),smoothstep(105,309,i))
			focus += Vector3(0,1.01,-0.09)
		else:
			var a := (i-309)/123.0
			focus = Vector3(35+8*a,1.43,-14)
			eye = Vector3(36+6*a,4.4-2*a,-5.7-2*a)
		game.camera.position = eye
		game.camera.look_at(focus)
		game.valley.contacts.update(game.hero,game.crowd,game.valley.fauna.flock,eye)
		for c in game.crowd: c.frame_visibility(eye,focus,false)
		await RenderingServer.frame_post_draw
		assert(root.get_texture().get_image().save_jpg(out+"%04d.jpg"%i,0.98)==OK)
		if i%60==0: print(i)
	game.sound.silence()
	await create_timer(0.36).timeout
	game.queue_free()
	await create_timer(0.32).timeout
	quit()
