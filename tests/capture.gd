extends SceneTree
func _init() -> void:
	call_deferred("run")
func shot(file: String) -> void:
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("/tmp/"+file+".png")
func run() -> void:
	var game := load("res://scenes/main/main.tscn").instantiate() as Node
	root.add_child(game)
	await shot("menu")
	game.act("new")
	game.ui.note_timer = 0
	await shot("play")
	game.sim.s.hour = 22.0
	game.valley.sun(22)
	await shot("night")
	game.sim.s.hour = 10.0
	game.valley.sun(10)
	game.act("people")
	await shot("people")
	game.act("build")
	game.camera.focus = Vector2(-9,5)
	game.camera.follow(game.sim,game.hero,0,true)
	Input.warp_mouse(Vector2(555,346))
	await shot("build")
	game.act("back")
	game.camera.focus = Vector2(10,-6)
	game.camera.altitude = 68
	game.camera.follow(game.sim,game.hero,0,true)
	await shot("map")
	game.queue_free()
	await create_timer(0.35).timeout
	quit()
