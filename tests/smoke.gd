extends SceneTree
var game: Node
func _init() -> void:
	call_deferred("run")

func press(key: Key) -> void:
	var e := InputEventKey.new()
	e.pressed = true
	e.keycode = key
	game._input(e)

func click(p: Vector2) -> void:
	var e := InputEventMouseButton.new()
	e.pressed = true
	e.button_index = MOUSE_BUTTON_LEFT
	e.position = p
	game._input(e)

func run() -> void:
	root.size = Vector2i(1280,720)
	game = load("res://scenes/main/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	click(Vector2(228,385))
	await process_frame
	await process_frame
	assert(game.ui.screen=="difficulty")
	click(Vector2(640,517))
	assert(game.ui.playing)
	var origin: Vector2 = game.sim.s.player
	var movement := InputEventKey.new()
	movement.keycode = KEY_W
	movement.pressed = true
	Input.parse_input_event(movement.duplicate())
	Input.flush_buffered_events()
	game.camera.move(game.sim,game.hero,0.1,true)
	assert(game.sim.s.player.y<origin.y)
	movement.pressed = false
	Input.parse_input_event(movement.duplicate())
	Input.flush_buffered_events()
	press(KEY_SPACE)
	game.camera.move(game.sim,game.hero,0.1,false)
	assert(game.camera.jump>0)
	for i in 12: game.camera.move(game.sim,game.hero,0.1,false)
	assert(game.camera.jump==0)
	press(KEY_V)
	assert(game.camera.overhead)
	press(KEY_B)
	game.camera.focus = Vector2(-16,6)
	game.camera.follow(game.sim,game.hero,0,true)
	press(KEY_R)
	click(Vector2(640,360))
	assert(game.sim.s.buildings.size()==11)
	press(KEY_P)
	await process_frame
	await process_frame
	click(Vector2(310,238))
	await process_frame
	await process_frame
	click(Vector2(724,357))
	assert(game.sim.s.people[1].job==5)
	press(KEY_Q)
	press(KEY_F3)
	await process_frame
	await process_frame
	assert(not game.ui.debug.is_empty())
	game.save("smoke")
	var state: Dictionary = game.sim.s.duplicate(true)
	game.restore("smoke")
	assert(game.sim.s==state)
	for i in 400: game.sim.tick(0.2)
	assert(game.sim.s.stock.madeira>88)
	assert(game.sim.s.counts.house==1)
	for page in ["pause","realm","help","load","credits","trade","stock","settings","confirm","people","build","inspect",""]:
		game.change(page)
		await process_frame
		await process_frame
	for kind in Catalog.ITEMS: assert(Craft.new().model(kind,10).get_surface_count()==1)
	game.queue_free()
	await create_timer(0.35).timeout
	print("OK: menu, câmera, rotação, obra, vaga, transporte, recarga, painéis e 16 modelos.")
	quit()
