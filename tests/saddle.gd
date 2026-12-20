extends SceneTree
func _init() -> void:
	call_deferred("run")

func run() -> void:
	root.size=Vector2i(850,680)
	var cam := Camera3D.new()
	root.add_child(cam)
	cam.position=Vector3(0,1.16,-5.0)
	cam.look_at(Vector3(0,0.97,0))
	cam.fov=25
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
	var pasture := preload("res://scenes/world/fauna.gd").new()
	root.add_child(pasture)
	for f in pasture.flock: f.model.visible=false
	var actor := Traveler.new(1)
	actor.dress(1)
	root.add_child(actor)
	var mount := preload("res://scenes/player/rider.gd")
	for i in 4:
		var angle: float = [0.,1.27,PI,4.65][i]
		cam.position = Vector3(5.8*sin(angle),1.93,-5.8*cos(angle))
		cam.look_at(Vector3(0,1.35,0))
		cam.fov=30
		for j in 40:
			actor.walk(Vector2.ZERO,1./60,false)
			mount.ride(pasture,3,actor,1./60)
		for f in 3: await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(folder+"/%d.png"%i)
	quit()
