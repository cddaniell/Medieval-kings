extends SceneTree
var game: Node
var out := "/tmp/living/"
# Use an isolated configuration to avoid modifying a player profile.
func _init() -> void:
	call_deferred("run")

func shot(file: String) -> void:
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.save_png(out+file+".png")
	print(file," ",img.get_size()," ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," chamadas, ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)," primitivas")

func frame_sample(name: String) -> void:
	var times := PackedFloat64Array()
	var start := Time.get_ticks_usec()
	for n in 7:
		await RenderingServer.frame_post_draw
		var now := Time.get_ticks_usec()
		times.append((now-start)*0.001)
		start = now
	times.sort()
	print(name," • 7 quadros em ms ",times," mediana ",times[3]," memória estática ", OS.get_static_memory_usage())

func still(p: Vector3, target: Vector3) -> void:
	game.set_process(false)
	game.hero.visible = false
	game.ui.visible = false
	game.camera.position = p
	game.camera.look_at(target)
	game.valley.stream(Vector2(target.x,target.z))
	game.valley.fauna.animate(0.0,Vector2(target.x,target.z))
	game.valley.contacts.update(game.hero,game.crowd,game.valley.fauna.flock,p)

func run() -> void:
	DirAccess.make_dir_recursive_absolute(out)
	root.size = Vector2i(1280,720)
	game = load("res://scenes/main/main.tscn").instantiate()
	root.add_child(game)
	await shot("Menu")
	game.act("new")
	game.ui.note_timer = 0
	await shot("Caminhada")
	game.ui.hide_interface = true
	await shot("Vale")
	await frame_sample("Médio")
	game.sim.s.hour = 21
	game.valley.sun(21)
	await shot("Anoitecer")
	game.sim.s.hour = 9
	game.valley.sun(9)
	game.act("build")
	game.camera.focus = Vector2(-9,5)
	game.camera.follow(game.sim,game.hero,0,true)
	Input.warp_mouse(Vector2(527,365))
	await shot("Obra")
	game.act("back")
	game.act("demo")
	game.ui.note_timer = 0
	game.act("view")
	game.camera.focus = Vector2(-5,2)
	game.camera.altitude = 60
	game.camera.follow(game.sim,game.hero,0,true)
	await shot("Aldeia")
	still(Vector3(28,2.3,-6),Vector3(39,0.5,-15))
	await shot("Ribeira")
	still(Vector3(-8.7,2.72,8.2),Vector3(-16,2.2,5.5))
	await shot("Padaria")
	still(Vector3(-14.8,2.51,24.8),Vector3(-16,2.38,17))
	await shot("Casa")
	still(Vector3(-2.5,2.5,4),Vector3(-2.5,2.5,11))
	game.hero.visible = true
	game.camera.position = Vector3(0.1,1.3,8.05)
	game.camera.look_at(Vector3(1.0,1.02,11.0))
	game.valley.contacts.update(game.hero,game.crowd,game.valley.fauna.flock,game.camera.position)
	await shot("Fundador")
	still(Vector3(-10,3.3,-11),Vector3(-10,3.5,-26))
	await shot("Moinho")
	still(Vector3(-3.4,1.52,9.4),Vector3(6,1.4,3.9))
	await shot("Feira")
	game.set_process(true)
	game.ui.visible = true
	game.act("new")
	game.ui.note_timer = 0
	game.camera.follow(game.sim,game.hero,0,true)
	game.act("settings")
	await shot("Preferencias")
	for j in 3: game.act("set/quality")
	game.act("back")
	game.act("back")
	game.ui.hide_interface = true
	await shot("Economico")
	await frame_sample("Econômico")
	game.queue_free()
	await create_timer(0.35).timeout
	quit()
