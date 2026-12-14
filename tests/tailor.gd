extends SceneTree
# Fixed cameras and ground, same mesh, material and locomotion as the game.
func _init() -> void:
	call_deferred("run")

func run() -> void:
	var args := OS.get_cmdline_user_args()
	var folder := args[0] if args.size() else "/tmp/fauna"
	DirAccess.make_dir_recursive_absolute(folder)
	root.size = Vector2i(960,540)
	var world := Node3D.new()
	root.add_child(world)
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-41,-33,0)
	light.light_energy = 0.88
	world.add_child(light)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("7e9286")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("fef5ed")
	env.ambient_light_energy = 0.5
	var camera := Camera3D.new()
	world.add_child(camera)
	camera.environment = env
	var models := []
	for i in [-1,2,1,3]:
		var actor := Traveler.new(i)
		world.add_child(actor)
		actor.position.x = (models.size()-1.5)*0.43
		actor.rotation.y = PI+0.21*(models.size()-1.5)
		actor.body.scale = Vector3.ONE
		models.append(actor)
	camera.position = Vector3(0,1.69,2.2)
	camera.fov = 26
	camera.look_at(Vector3(0,1.485,0))
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(folder+"/cast.png")
	for i in models.size():
		if i==0:
			models[i].visible = false
			var soldier := Traveler.new(5)
			world.add_child(soldier)
			soldier.transform = models[i].transform
			models[i] = soldier
		models[i].dress(1 if i<2 else 2)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(folder+"/soldiers.png")
	world.queue_free()
	await process_frame
	quit()
