extends SceneTree
var game: Node
var folder := "/tmp/km-council/"
func _init() -> void:
	call_deferred("run")

func click(action: String) -> void:
	await process_frame
	await process_frame
	for b in game.ui.buttons:
		if b[1]==action:
			var event := InputEventMouseButton.new()
			event.button_index = MOUSE_BUTTON_LEFT
			event.pressed = true
			event.position = b[0].get_center()
			game._input(event)
			return
	assert(false,"Missing "+action)

func capture(name: String) -> void:
	if DisplayServer.get_name()=="headless": return
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(folder+name+".png")

func run() -> void:
	DirAccess.make_dir_recursive_absolute(folder)
	root.size = Vector2i(1280,720)
	game = load("res://scenes/main/main.tscn").instantiate()
	root.add_child(game)
	await click("difficulty")
	await click("level/3")
	await click("new")
	game.ui.note_timer = 0
	game.change("realm")
	await click("council")
	await capture("Mapa")
	await click("d/tab1")
	await click("d/offer")
	await capture("Carta")
	await click("d/refuse")
	await click("d/tab4")
	await click("d/level5")
	await capture("Rivais")
	await click("d/tab2")
	await click("d/gather")
	await click("d/attack")
	assert(game.sim.s.council.war.is_empty())
	await capture("Confirmar")
	await click("d/attack")
	await click("d/six")
	assert(game.sim.s.council.war.stage==1)
	await capture("Marcha")
	await click("d/six")
	await click("d/six")
	assert(game.sim.s.council.war.stage==4)
	await click("d/settle")
	await click("d/settle")
	await click("d/six")
	await click("d/tab3")
	await click("d/governor")
	assert(game.sim.s.council.regions[0].governor)
	await capture("Governo")
	await click("d/tab0")
	await click("d/visit")
	game.camera.follow(game.sim,game.hero,0,true)
	await capture("Passo")
	game.act("new")
	game.change("council")
	game.act("d/gather")
	game.act("d/attack")
	game.act("d/attack")
	game.act("d/level0")
	assert(game.ui.council.confirm=="peaceful" and game.sim.s.council.level!=0)
	game.act("d/peaceful")
	game.act("d/six")
	assert(game.sim.s.council.level==0 and not game.sim.s.council.war and not game.sim.s.council.army)
	print("OK • confirmação e armistício durante conflito")
	print("OK • cliques de campanha, mapa, carta, convocação, confirmação, marcha, paz e administração.")
	game.sound.silence()
	await create_timer(0.36).timeout
	game.queue_free()
	await create_timer(0.4).timeout
	quit()
