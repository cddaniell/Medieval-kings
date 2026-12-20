extends SceneTree

func _init() -> void:
	call_deferred("run")

func run() -> void:
	var game := load("res://scenes/main/main.tscn").instantiate() as Node
	root.add_child(game)
	game.set_process(false)
	game.act("demo")
	var dress := Traveler.new(0)
	root.add_child(dress)
	var moved := false
	for frame in 360:
		var speed := 4.7 if frame<180 else 0.0
		dress.crouching = frame>=240
		dress.position.z -= speed/60
		dress.walk(Vector2(0,-speed),1./60,false)
		for name in ["DrapeFront","DrapeBack","EdgeFront","EdgeBack"]:
			var idx: int = dress.joints[name]
			var delta := dress.rig.get_bone_pose_position(idx)-dress.rig.get_bone_rest(idx).origin
			assert(delta.is_finite() and delta.length()<1.0)
			assert(delta.z<=0 if name.ends_with("Front") else delta.z>=0)
			moved = moved or absf(delta.z)>0.08
	assert(moved)
	for i in 6:
		var actor: Traveler = game.crowd[i]
		for uniform in [1,2,0]:
			actor.dress(uniform)
			assert(actor.rig.get_bone_count()==23)
			actor.walk(Vector2.ZERO,.05)
	var group: Array[Vector2] = [Vector2(17,17)]
	var separate: Vector2 = game.separate(Vector2(17.1,17),group,2)
	assert(separate.distance_to(group[0])>=0.74)
	var pasture = game.valley.fauna
	for creature in pasture.flock: creature.model.visible=false
	var horse: Node3D = pasture.flock[3].model
	horse.visible=true
	horse.position=Vector3.ZERO
	horse.rotation.y=0
	assert(pasture.blocks_step(Vector2(0,0.85),Vector2(0,0.70)))
	assert(not pasture.blocks_step(Vector2(0,0.61),Vector2(0,0.68)))
	assert(not pasture.blocks_step(Vector2(0,1.1),Vector2(0,1.0)))
	horse.rotation.y=PI/2
	assert(pasture.blocks_step(Vector2(.83,0),Vector2(.68,0)))
	var cam: ViewRig = game.camera
	var actor: Traveler = game.hero
	game.sim.s.yaw=0
	actor.position=Land.at(Vector2(-8,8))
	cam.focus=Vector2(-8,8)
	cam.overhead=false
	cam.distance=4
	cam.follow(game.sim,actor,0,true)
	assert(cam.position.z<9.5 and cam.position.z>=8)
	print("OK • tecido em 360 poses, trocas de uniforme, colisão com cavalo e câmera diante de tronco")
	dress.queue_free()
	game.sound.silence()
	await create_timer(.4).timeout
	game.queue_free()
	await process_frame
	quit()
