extends SceneTree
const Plan := Settlement.Walls
var game: Node
var folder := "/tmp/banners/"
func _init() -> void:
	call_deferred("run")

func capture(name: String) -> void:
	await process_frame
	await process_frame
	if DisplayServer.get_name()=="headless": return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(folder+name+".png")

func click(p: Vector2) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = true
	e.position = p
	game._input(e)

func action(key: String) -> void:
	await process_frame
	await process_frame
	for b in game.ui.buttons:
		if b[1]==key:
			click(b[0].get_center())
			return
	assert(false,"Falta botão "+key)

func run() -> void:
	DirAccess.make_dir_recursive_absolute(folder)
	root.size = Vector2i(1280,720)
	game = load("res://scenes/main/main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.act("new")
	game.act("build")
	await action("walls")
	assert(game.ui.screen=="walls")
	var sim: Settlement = game.sim
	var camera: ViewRig = game.camera
	var w: Dictionary = sim.s.council
	var ui: Hud = game.ui
	var fort = game.fort
	camera.focus = Vector2(0,22)
	camera.altitude = 36
	camera.follow(sim,game.hero,0,true)
	await action("fort/2")
	click(camera.unproject_position(Land.at(Vector2(-14,26))))
	assert(fort.anchor!=Vector2.INF)
	var dest := camera.unproject_position(Land.at(Vector2(14,26)))
	fort.aim(game,dest)
	ui.note_timer = 0
	await capture("preview")
	click(dest)
	assert(sim.s.ramparts.size()==1 and fort.models.size()==1)
	assert(sim.s.ramparts[0].type==2 and not sim.routes.blocked(Vector2(0,26)))
	fort.act(game,"cut")
	game._process(0.1)
	camera.position = Vector3(-9,5,42)
	camera.look_at(Vector3(0,3.2,26))
	ui.visible = false
	await capture("gate")
	ui.visible = true
	camera.follow(sim,game.hero,0,true)
	await action("fort/operate")
	fort.aim(game,Vector2.ZERO)
	await action("fort/toggle0")
	assert(sim.routes.blocked(Vector2(0,26)))
	var leaves: Node = fort.models[0].get_child(0)
	leaves._process(1.0)
	assert(leaves.closed and leaves.angle==0)
	if DisplayServer.get_name()!="headless":
		camera.position = Vector3(-9,5,42)
		camera.look_at(Vector3(0,3.2,26))
		ui.visible = false
		await capture("closed")
		ui.visible = true
	await action("fort/toggle0")
	assert(not sim.routes.blocked(Vector2(0,26)))
	game.act("provinces")
	await capture("chart")
	for id in [2,1,0]:
		click(ui.atlas.offset+ui.atlas.POINTS[id])
		assert(ui.council.id==id)
	await action("map/gather")
	assert(w.army.size()==6)
	game.villagers(0.1)
	for i in 6: assert(game.crowd[i].colours==1 and game.crowd[i].skin.mesh!=game.crowd[i].civilian)
	await action("map/attack")
	assert(not w.war)
	await action("map/attack")
	assert(w.war)
	await action("map/six")
	assert(w.war.stage==1)
	await capture("march")
	await action("map/six")
	await action("map/six")
	assert(w.war.stage==4 and w.regions[0].lord!=-1)
	await capture("control")
	await action("map/settle")
	await action("map/settle")
	assert(w.regions[0].lord==-1)
	await action("map/six")
	assert(not w.army and not w.war)
	await capture("domain")
	game.villagers(0.1)
	for i in 6: assert(game.crowd[i].colours==0 and game.crowd[i].skin.mesh==game.crowd[i].civilian)
	game.save("rapido")
	game.restore("rapido")
	assert(game.fort.models.size()==1 and game.sim.s.council.regions[0].lord==-1)
	game.act("walls")
	await action("fort/remove")
	assert(game.sim.s.ramparts.size()==1)
	await action("fort/remove")
	assert(not game.sim.s.ramparts and not game.fort.models)
	print("OK interface de muralha, mapa, 6 uniformes, campanha, cessão, desmobilização e recarga")
	game.sound.silence()
	await create_timer(0.36).timeout
	game.queue_free()
	await create_timer(0.32).timeout
	quit()
