extends SceneTree
func _init() -> void:
	call_deferred("run")

func run() -> void:
	root.size = Vector2i(1280,720)
	var game := load("res://scenes/main/main.tscn").instantiate() as Node
	root.add_child(game)
	game.set_process(false)
	game.act("demo")
	var p: Profile = game.profile
	for i in 6:
		game.act("set/quality")
		assert(p.values.quality==(3+i)%6)
		if p.values.quality==5:
			assert(game.camera.far==200 and p.values.crowd==24)
			assert(is_equal_approx(root.scaling_3d_scale,0.65))
			assert(not p.values.grass and not p.values.surface)
		else: assert(game.camera.far>=260)
		assert(game.valley.light.shadow_enabled==(p.tier()>0))
	game.act("set/fov")
	game.act("set/shoulder")
	assert(game.camera.fov==64 and game.camera.shoulder)
	assert(Profile.new().values==p.values)
	game.camera.overhead = false
	for i in 24:
		game.hero.crouching = true
		game.hero.walk(Vector2.ZERO,0.05)
		game.camera.follow(game.sim,game.hero,0.05,true)
	assert(game.hero.duck>0.98)
	var low: float = game.camera.position.y
	for i in 24:
		game.hero.crouching = false
		game.hero.walk(Vector2.ZERO,0.05)
		game.camera.follow(game.sim,game.hero,0.05,true)
	assert(game.camera.position.y>low+0.12)
	var weather = game.valley.weather
	for mode in [2,3,1]:
		p.values.climate = mode
		p.apply(game.valley)
		for j in 60: weather.cycle(game.sim.s,game.camera,game.valley,0.1)
		assert(weather.drops.emitting==(mode==2))
		assert(weather.snow.emitting==(mode==3))
		assert(is_equal_approx(weather.wet,1.0 if mode==2 else 0.0))
	if DisplayServer.get_name()!="headless":
		game.change("visual")
		game.ui.queue_redraw()
		for j in 4: await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0])
	print("OK • seis perfis, ombro e FOV, persistência, câmera ao agachar, chuva, neve e céu aberto")
	game.sound.silence()
	await create_timer(.42).timeout
	game.queue_free()
	await process_frame
	quit()
