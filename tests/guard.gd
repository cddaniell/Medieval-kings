extends SceneTree
func _init() -> void:
	call_deferred("run")

func run() -> void:
	root.size=Vector2i(1000,660)
	var cam := Camera3D.new()
	root.add_child(cam)
	cam.position=Vector3(1.6,1.46,-4.8)
	cam.look_at(Vector3(0,1.07,0))
	cam.fov=27
	var sun := DirectionalLight3D.new()
	root.add_child(sun)
	sun.rotation_degrees=Vector3(-38,147,0)
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=10
	var env := Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("353f39")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("ccbfae")
	env.ambient_light_energy=.39
	cam.environment=env
	var soldiers: Array[Traveler] = []
	for i in 2:
		var model := Traveler.new(i)
		root.add_child(model)
		model.dress(1+i)
		model.position.x = -0.83+1.66*i
		model.face_other = 1
		model.rotation.y=PI*0.5
		soldiers.append(model)
	for j in 125:
		for model in soldiers:
			model.walk(Vector2.ZERO,1./60)
			for key in ["ArmL","ArmR","HandR","HandL","Spine"]:
				assert(model.rig.get_bone_pose_rotation(model.joints[key]).is_normalized())
		if j in [32,49,98] and DisplayServer.get_name()!="headless":
			for model in soldiers: model.rotation.y=0
			for f in 3: await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0]+str(j)+".png")
			for model in soldiers: model.rotation.y=PI*0.5
	for model in soldiers:
		assert(model.clash>0.98)
		model.dress(0)
		model.face_other=0
		for j in 60: model.walk(Vector2.ZERO,1./60)
		assert(model.clash<0.002 and model.skin.mesh==model.civilian)
	print("OK • duas guardas, golpe e retorno à roupa civil")
	quit()
