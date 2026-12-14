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
	var fauna := preload("res://scenes/world/fauna.gd").new()
	world.add_child(fauna)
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
	var species := {}
	for f in fauna.flock:
		f.model.visible = false
		species[f.species] = f
	for key in species:
		if args.size()>1 and key!="Cow": continue
		var f: Dictionary = species[key]
		var model: Node3D = f.model
		var bounds := AABB()
		for part in model.find_children("*","MeshInstance3D",true,false):
			var box: AABB = (model.global_transform.affine_inverse()*part.global_transform)*part.get_aabb()
			bounds = box if bounds.size==Vector3.ZERO else bounds.merge(box)
		var scale3 := model.scale
		var center := bounds.get_center()*scale3
		var size := bounds.size*scale3
		var dist := maxf(2.1,size.length()*1.2)
		camera.fov = rad_to_deg(2*atan(maxf(size.y*0.64,size.x*0.35)/dist))
		model.visible = true
		var steps := 150 if args.size()>1 else 3
		for j in steps:
			var a: float = (j*TAU/steps) if steps>3 else [0.0,1.06,3.51][j]
			if steps>3:
				f.speed = 0.35*(1.0-smoothstep(62,96,j))
				f.stride += f.speed*0.15
				fauna.pose_animal(f,model,j/30.0)
			model.position = Vector3.ZERO
			model.rotation = Vector3.ZERO
			var pos := Vector3(sin(a),0.11+0.31*sin(2*a)*sin(2*a),cos(a))
			camera.position = center+pos.normalized()*dist
			camera.look_at(center)
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(folder+"/%s-%03d.png"%[key,j])
		model.visible = false
	world.queue_free()
	await process_frame
	quit()
