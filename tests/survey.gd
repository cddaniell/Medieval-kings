extends SceneTree
func _init():
	call_deferred("run")
func run():
	var args=OS.get_cmdline_user_args()
	var folder=args[0]
	DirAccess.make_dir_recursive_absolute(folder)
	root.size=Vector2i(int(args[1]),int(args[1])*9/16)
	var start=Time.get_ticks_msec()
	var game=load("res://scenes/main/main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.act(args[2])
	if args.size()>3:
		var preset := Profile.NAMES.find(args[3])
		assert(preset>=0)
		game.profile.values.quality = (preset+Profile.NAMES.size()-1)%Profile.NAMES.size()
		game.act("set/quality")
		print("PROFILE ",args[3])
	game.ui.visible=false
	game.camera.overhead=false
	game.camera.focus=game.sim.s.player
	game.camera.follow(game.sim,game.hero,0,true)
	print("INIT ms ",Time.get_ticks_msec()-start)
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(),true)
	for shot in 3:
		var times=[]
		for i in 17:
			var t=Time.get_ticks_usec()
			game._process(0.03333)
			if shot==1:
				game.camera.position=Vector3(1.5,2.2,10.7)
				game.camera.look_at(Vector3(-2.1,2.65,-6))
			if shot==2:
				game.camera.position=Vector3(-35,47,80)
				game.camera.look_at(Vector3(-4,2,2))
			await RenderingServer.frame_post_draw
			if i>=5: times.append((Time.get_ticks_usec()-t)/1000.0)
		print("BENCH ",shot," ",JSON.stringify(times)," draws ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," video ",Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)," RAM ",OS.get_static_memory_usage()," gpu ",RenderingServer.viewport_get_measured_render_time_gpu(root.get_viewport_rid())," cpu ",RenderingServer.viewport_get_measured_render_time_cpu(root.get_viewport_rid()))
		root.get_texture().get_image().save_png(folder+"/"+str(shot)+".png")
	game.sound.silence()
	await create_timer(0.42).timeout
	game.queue_free()
	await process_frame
	quit()
