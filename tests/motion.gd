extends SceneTree
## Check controller and actual rigid rest axes at three frame rates.
func _init() -> void:
	call_deferred("run")

func key(code: Key, held: bool) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = held
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func run() -> void:
	var game := load("res://scenes/main/main.tscn").instantiate() as Node
	root.add_child(game)
	game.set_process(false)
	var hero: Traveler = game.hero
	var camera: ViewRig = game.camera
	for fps: int in [30,60,120]:
		game.act("new")
		game.sim.s.player = Vector2(17,17)
		var dt := 1.0/fps
		key(KEY_W,true)
		var strikes := 0
		var max_slip := 0.0
		var previous := Vector3.ZERO
		var last_support := false
		var max_jump := 0.0
		var last_hip := 0.0
		for frame in 6*fps:
			if frame==2*fps: key(KEY_SHIFT,true)
			if frame==4*fps:
				key(KEY_W,false)
				key(KEY_SHIFT,false)
			var before := camera.velocity
			camera.move(game.sim,hero,dt,true)
			assert(camera.velocity.distance_to(before)<15.71*dt)
			assert(is_finite(hero.body.position.y))
			if frame==fps: assert(is_equal_approx(camera.velocity.length(),ViewRig.WALK))
			if frame==3*fps: assert(is_equal_approx(camera.velocity.length(),ViewRig.RUN))
			if frame==4*fps: assert(camera.velocity.length()>0)
			if frame>=5*fps: assert(camera.velocity==Vector2.ZERO and hero.gait.activity<0.01)
			if frame>0: max_jump = maxf(max_jump,absf(hero.body.position.y-last_hip))
			last_hip = hero.body.position.y
			if hero.gait.strike: strikes+=1
			var foot: Vector3 = hero.rig.global_transform*hero.rig.get_bone_global_pose(hero.joints.FootL).origin
			var support := hero.gait.phase<hero.gait.stance*0.65
			if last_support and support and ((frame>fps and frame<2*fps) or (frame>3*fps and frame<4*fps)):
				max_slip = maxf(max_slip,absf(foot.z-previous.z))
			last_support = support
			previous = foot
			for bone in hero.rig.get_bone_count():
				assert(hero.rig.get_bone_pose_rotation(bone).is_normalized())
		assert(strikes>=9 and strikes<=13)
		assert(max_slip<0.015)
		assert(max_jump<0.085)
		var at_rest := hero.position
		var head := hero.rig.get_bone_pose_rotation(hero.joints.Head)
		for frame in fps: camera.move(game.sim,hero,dt,true)
		assert(hero.position==at_rest and not hero.rig.get_bone_pose_rotation(hero.joints.Head).is_equal_approx(head))
		print("Movimento a ",fps," Hz • contatos ",strikes," • deslocamento máximo em apoio estável Z (m/quadro) ",max_slip," • variação máxima Y da bacia (m/quadro) ",max_jump," • fim ",at_rest)
		camera.vy = 6.3
		var landed := false
		for frame in fps:
			camera.move(game.sim,hero,dt,true)
			if hero.gait.impact>0.9: landed = true
		assert(landed and camera.jump==0)
	var resident: Traveler = game.crowd[0]
	resident.position = camera.position-Vector3.UP*1.5
	resident.frame_visibility(camera.position,hero.position,true)
	assert(not resident.body.visible)
	resident.position = camera.position+Vector3.RIGHT*4
	resident.frame_visibility(camera.position,hero.position,false)
	assert(resident.body.visible and resident.skin.material_override==resident.fabric and resident.fabric in Traveler.dyes)
	print("OK • desobstrução de câmera e retorno à visibilidade.")
	# Turn sharply, then measure when the actor settles again.
	game.act("new")
	key(KEY_W,true)
	for i in 60: camera.move(game.sim,hero,1.0/60,true)
	key(KEY_W,false)
	key(KEY_S,true)
	for i in 70:
		var before := hero.rotation.y
		camera.move(game.sim,hero,1.0/60,true)
		assert(absf(angle_difference(before,hero.rotation.y))<=10.31/60)
	assert(cos(hero.rotation.y)<-0.99)
	key(KEY_S,false)
	for i in 60: camera.move(game.sim,hero,1.0/60,true)
	assert(camera.velocity.is_zero_approx() and not hero.gait.settling)
	var fauna: Node3D = game.valley.fauna
	var hen: Dictionary = fauna.flock[0]
	var moving := false
	var resting := false
	for i in 480:
		var old: Vector2 = hen.pos
		fauna.animate(1.0/60,Vector2.ZERO)
		assert(old.distance_to(hen.pos)<0.012)
		if hen.speed>0.2: moving = true
		if moving and hen.speed<0.02: resting = true
	assert(moving and resting)
	print("OK • meia-volta, estabilização e pausa de uma ave após caminhar.")
	game.queue_free()
	await create_timer(0.36).timeout
	print("OK • caminhada, corrida, frenagem, repouso e pouso.")
	quit()
