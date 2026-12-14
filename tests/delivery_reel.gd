extends SceneTree
## Door approach through gameplay input, then a tracked delivery.
func _init() -> void:
	call_deferred("run")

func run() -> void:
	var out := "/tmp/km-delivery/"
	DirAccess.make_dir_recursive_absolute(out)
	root.size = Vector2i(960,540)
	var game := load("res://scenes/main/main.tscn").instantiate() as Node
	root.add_child(game)
	game.set_process(false)
	game.act("bread_demo")
	game.change("")
	game.ui.visible = false
	var sim: Settlement = game.sim
	var oven: Dictionary = sim.s.buildings.back()
	sim.s.player = oven.pos+Vector2(0,9)
	game.camera.move(sim,game.hero,0.0,false)
	game.camera.follow(sim,game.hero,0,true)
	for i in 210:
		if i in [4,81]:
			var key := InputEventKey.new()
			key.keycode = KEY_W
			key.pressed = i==4
			Input.parse_input_event(key)
			Input.flush_buffered_events()
		if i==99:
			assert(sim.assign(1,8)=="")
			for j in 480:
				sim.tick(0.2)
				if sim.s.people[1].cargo.get("farinha",0): break
			var miller: Dictionary = sim.s.people[1]
			assert(miller.cargo.get("farinha",0)==6)
			var actor: Traveler = game.crowd[1]
			actor.last_pose = miller.pos
			actor.position = Land.at(miller.pos)
			game.camera.overhead = true
			game.ui.speed = 2
		game._process(1.0/30)
		if i>=99:
			var folk: Traveler = game.crowd[1]
			var pos := folk.position
			game.camera.position = pos+Vector3(2.66,1.51,2.64)
			game.camera.look_at(pos+Vector3.UP*1.06)
			folk.frame_visibility(game.camera.position,pos,false)
			game.valley.contacts.update(game.hero,game.crowd,game.valley.fauna.flock,game.camera.position)
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_jpg(out+"%04d.jpg"%i,0.97)
		if i%50==0: print(i)
	game.sound.silence()
	await create_timer(0.38).timeout
	game.queue_free()
	await create_timer(0.38).timeout
	quit()
