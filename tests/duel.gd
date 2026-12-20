extends SceneTree

func _init() -> void:
	call_deferred("run")

func run() -> void:
	root.size = Vector2i(960,540)
	var output := OS.get_cmdline_user_args()
	var game := load("res://scenes/main/main.tscn").instantiate() as Node
	root.add_child(game)
	game.set_process(false)
	game.act("demo")
	game._process(0.04)
	var state: Dictionary = game.sim.s.duplicate(true)
	var key := InputEventKey.new()
	key.keycode = KEY_G
	key.pressed = true
	game._input(key)
	var d = game.duel
	assert(d.active)
	print("Centro ",d.center)
	for i in 80: game._process(0.01)
	if output and DisplayServer.get_name()!="headless":
		for j in 3: await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(output[0]+"/duel08.png")
	for side in [-1,1]:
		d.reset()
		d.team[0].pos = d.center+Vector2.DOWN*0.69
		d.team[1].pos = d.center+Vector2.UP*0.69
		d.decision = 9
		d.team[0].strike(side)
		for i in 90:
			game._process(0.01)
			if i==45 and side==1 and output and DisplayServer.get_name()!="headless":
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png(output[0]+"/cut08.png")
		assert(d.team[1].health==75)
	d.reset()
	d.decision = 10
	d.team[0].strike(1)
	for i in 9: game._process(0.1)
	assert(d.team[1].health==100)
	d.reset()
	d.team[0].dodge(Vector2.DOWN)
	for i in 4: game._process(0.1)
	assert(d.team[0].pos.y>d.center.y+2 and d.team[0].stamina==69)
	d.reset()
	d.defending = true
	for i in 220: game._process(0.01)
	print("Guarda ",d.team[0].health," ",d.team[0].stamina)
	assert(d.team[0].health==100 and d.team[0].stamina<100)
	d.reset()
	for i in 240:
		game._process(0.1)
		if d.result: break
	assert(d.result=="Vitória da guarda")
	game._input(key)
	assert(not d.active and game.ui.visible and game.sim.s==state)
	game.sim.open_council(0)
	game.sim.s.council.level = 0
	game._input(key)
	assert(d.active and d.level==0)
	for j in 50: game._process(0.1)
	assert(d.team[0].health==100 and d.team[1].phase=="idle")
	game._input(key)
	print("OK • duelo, lâmina, guarda, desfecho e campanha preservada")
	game.sound.silence()
	await create_timer(0.42).timeout
	game.queue_free()
	await process_frame
	quit()
