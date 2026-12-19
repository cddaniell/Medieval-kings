extends SceneTree
func _init():
	call_deferred("run")
func run():
	root.size=Vector2i(800,600)
	var cam=Camera3D.new()
	root.add_child(cam)
	cam.position=Vector3(.26,1.7,-1.46)
	cam.look_at(Vector3(0,1.627,0))
	cam.fov=21
	var light=DirectionalLight3D.new()
	root.add_child(light)
	light.rotation_degrees=Vector3(-28,153,0)
	light.shadow_enabled=true
	light.directional_shadow_max_distance=3
	var env=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("353f39")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("ccbfae")
	env.ambient_light_energy=.55
	cam.environment=env
	for i in [-1,0,3]:
		var model=Traveler.new(i)
		root.add_child(model)
		model.body.scale=Vector3.ONE
		for j in 4: await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0]+str(i)+".png")
		model.queue_free()
		await process_frame
	quit()
