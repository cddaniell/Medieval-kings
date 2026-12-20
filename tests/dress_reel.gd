extends SceneTree
func _init() -> void:
	call_deferred("run")

func run() -> void:
	root.size=Vector2i(960,540)
	var cam := Camera3D.new()
	root.add_child(cam)
	cam.position=Vector3(0,1.16,-5.0)
	cam.look_at(Vector3(0,0.97,0))
	cam.fov=28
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
	var cast: Array[Traveler] = []
	for i in 3:
		var actor := Traveler.new([-1,0,3][i])
		root.add_child(actor)
		cast.append(actor)
		actor.position.x=(i-1)*1.13
		if i==2: actor.dress(1)
	var speed := 0.0
	var stage := Node3D.new()
	root.add_child(stage)
	for actor in cast: actor.reparent(stage)
	for frame in 168:
		var t := frame/24.0
		var target := 1.72 if t<1.5 else (4.8 if t<4 else 0.0)
		speed=move_toward(speed,target,.46)
		for actor in cast:
			actor.crouching = t>4.7 and t<6.25
			actor.position.z -= speed/24
			actor.walk(Vector2(0,-speed),1./24,false)
		stage.position=Vector3.ZERO
		stage.rotation.y=TAU*smoothstep(.5,5.8,t)
		stage.position=stage.basis.z*(-cast[0].position.z)
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(folder+"/%04d.png"%frame)
	stage.queue_free()
	await process_frame
	var pasture := preload("res://scenes/world/fauna.gd").new()
	root.add_child(pasture)
	for creature in pasture.flock: creature.model.visible=false
	var guard := Traveler.new(1)
	root.add_child(guard)
	guard.dress(1)
	cam.fov=31
	for i in 72:
		var a := i*.035-.45
		cam.position=Vector3(5.95*sin(a),1.6,-5.95*cos(a))
		cam.look_at(Vector3(0,1.34,0))
		guard.walk(Vector2.ZERO,1./24,false)
		pasture.elapsed+=1./24
		preload("res://scenes/player/rider.gd").ride(pasture,3,guard,1./24)
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(folder+"/%04d.png"%(168+i))
	quit()
