extends SceneTree
func _init() -> void:
	call_deferred("run")

func run() -> void:
	root.size=Vector2i(896,504)
	var cam := Camera3D.new()
	root.add_child(cam)
	cam.position=Vector3(1.6,1.46,-4.8)
	cam.look_at(Vector3(0,1.07,0))
	cam.fov=27
	var sun := DirectionalLight3D.new()
	root.add_child(sun)
	sun.rotation_degrees=Vector3(-38,147,0)
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=5
	var env := Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("353f39")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("ccbfae")
	env.ambient_light_energy=.39
	cam.environment=env
	var folder := OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(folder)
	var frame := 0
	for scene in 3:
		var cast: Array[Traveler] = []
		var stage := Node3D.new()
		root.add_child(stage)
		for i in (2 if scene==2 else 1):
			var actor := Traveler.new(i if scene==2 else scene-1)
			stage.add_child(actor)
			cast.append(actor)
			actor.body.scale=Vector3.ONE
			if scene==2:
				actor.dress(i+1)
				actor.position.z=0.77-1.54*i
				actor.rotation.y=PI/2
				actor.face_other=1
				stage.rotation.y=-PI/2
			else:
				actor.breath=1.55
				actor.greeting=1.8
		for j in (96 if scene==2 else 68):
			if scene==2:
				cam.position=Vector3(1.35-j*.026,1.42,-4.84)
				cam.fov=27
				cam.look_at(Vector3(0,1.09,0))
			else:
				cam.position=Vector3(.4-j*.012,1.73,-1.47)
				cam.look_at(Vector3(0,1.62,0))
				cam.fov=22
			for actor in cast: actor.walk(Vector2.ZERO,1./24)
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(folder+"/%04d.png"%frame)
			frame+=1
		stage.queue_free()
		await process_frame
	quit()
