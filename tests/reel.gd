extends SceneTree
## Capture from the game at fixed simulation steps. Use --fixed-fps 30.
## The first shot uses W and the gameplay camera. Subsequent views use a dolly.
var game: Node
var out := "/tmp/km-motion/"
const FPS := 30

func _init() -> void:
	call_deferred("run")

func press(code: Key, on: bool) -> void:
	var key := InputEventKey.new()
	key.keycode = code
	key.pressed = on
	Input.parse_input_event(key)
	Input.flush_buffered_events()

func pan(p: Vector3, target: Vector3, hour: float) -> void:
	game.set_process(false)
	game.hero.visible = false
	game.ui.visible = false
	game.camera.position = p
	game.camera.look_at(target)
	var focus := Vector2(target.x,target.z)
	game.valley.stream(focus)
	game.valley.sun(hour)
	game.valley.fauna.animate(1.0/FPS,focus)
	game.valley.animate(1.0/FPS)
	game.villagers(1.0/FPS)
	game.valley.contacts.update(game.hero,game.crowd,game.valley.fauna.flock,p)

func run() -> void:
	DirAccess.make_dir_recursive_absolute(out)
	root.size = Vector2i(1280,720)
	game = load("res://scenes/main/main.tscn").instantiate()
	root.add_child(game)
	game.act("new")
	game.ui.hide_interface = true
	var timing := "--timing" in OS.get_cmdline_user_args()
	var contacts: FileAccess
	if timing:
		contacts = FileAccess.open(out+"contacts.txt",FileAccess.WRITE)
		for i in 3: await process_frame
	else:
		for i in 3: await RenderingServer.frame_post_draw
	for i in 21*FPS:
		await process_frame
		if i==7: press(KEY_W,true)
		if i==81: press(KEY_W,false)
		if i==90:
			game.act("new")
			game.ui.hide_interface = true
			game.set_process(false)
			game.sim.s.player = Vector2(17,17)
			game.camera.move(game.sim,game.hero,0.0,false)
		if i>=90 and i<300:
			if i==101: press(KEY_W,true)
			if i==158: press(KEY_SHIFT,true)
			if i==244:
				press(KEY_SHIFT,false)
				press(KEY_W,false)
			game._process(1.0/FPS)
			# Track from the side without moving the character off its real path.
			var focus: Vector3 = game.hero.position
			var from := Vector3(-3.42,1.22,0.68).lerp(Vector3(-3.42,1.3,-1.26),smoothstep(0.0,1.0,(i-90)/210.0))
			game.camera.position = focus+from
			game.camera.look_at(focus+Vector3(0,1.01,-0.09))
			game.valley.contacts.update(game.hero,game.crowd,game.valley.fauna.flock,game.camera.position)
		if i==300: game.act("demo")
		if i>=300:
			if i%6==0: game.sim.tick(0.2)
			var t := ((i-300)%80)/80.0
			if i<380:
				pan(Vector3(27.3+1.5*t,2.9-0.72*t,-5.5-1.65*t),Vector3(39,0.5,-15),9.4)
			elif i<460:
				pan(Vector3(-14+5*t,3.71,-9.7),Vector3(-9.7,3.94,-26),10.2)
			elif i<540:
				pan(Vector3(-2.85,1.72+0.64*t,10.6-2.43*t),Vector3(6,1.65,3.9-1.69*t),9.2)
			else:
				t = (i-540)/90.0
				pan(Vector3(1.56-0.75*t,1.73+0.85*t,15.1-2.4*t),Vector3(0.45,2.43,-6.7),21.0)
		if timing:
			if i>=300: break
			# Manual stepping starts on frame 90, earlier frames run after process_frame.
			if i<90: game.set_process(false)
			if i<90: game._process(1.0/FPS)
			if game.hero.gait.strike: contacts.store_line("%d %.4f"%[i,game.hero.gait.running])
			continue
		await RenderingServer.frame_post_draw
		var image := root.get_texture().get_image()
		if image.save_jpg(out+"%04d.jpg"%i,0.97)!=OK:
			quit(1)
			return
		if i%FPS==0: print("Frame ",i)
	if timing: contacts.close()
	game.sound.silence()
	await create_timer(0.45).timeout
	game.queue_free()
	await create_timer(0.36).timeout
	quit()
