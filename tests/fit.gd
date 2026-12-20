extends SceneTree
func _init() -> void:
	call_deferred("run")

func run() -> void:
	root.size=Vector2i(1250,580)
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
	var cast: Array[Traveler] = []
	for i in 4:
		var actor := Traveler.new([-1,0,3,1][i])
		root.add_child(actor)
		actor.position.x = (i-1.5)*1.09
		if i==3: actor.dress(1)
		cast.append(actor)
	for shot in 6:
		for i in cast.size():
			var actor := cast[i]
			var speed: float = [0.,1.8,4.8,0.,4.8,1.8][shot]
			actor.crouching = shot==3
			var yaw: float = [0.,.35,1.24,.57,PI,-.82][shot]
			if shot==3 and i==0: yaw=1.15
			if shot==5 and i==1: actor.carry({"madeira":4})
			actor.rotation.y=yaw
			for j in 49:
				var vel := Vector2(0,-speed).rotated(-yaw)
				actor.position+=Vector3(vel.x,0,vel.y)/60
				actor.walk(vel,1./60,false)
			actor.position=Vector3((i-1.5)*1.09,0,0)
		for f in 3: await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(folder+"/%d.png"%shot)
	quit()
