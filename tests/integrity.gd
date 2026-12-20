extends SceneTree

func _init() -> void:
	call_deferred("run")

func run() -> void:
	var sim := Settlement.new()
	var s := sim.s
	var original := s.duplicate(true)
	assert(sim.validate("impossível",Vector2.ZERO,0)!="")
	for pair in [[-1,5],[10,5],[0,-2],[0,99]]: assert(sim.assign(pair[0],pair[1])!="")
	assert(s==original)
	for stock in [19,20,21,23]:
		sim = Settlement.new()
		s = sim.s
		var b := sim.building("house",Vector2(-16,6),0)
		b.progress = 1.0
		s.buildings.append(b)
		s.stock["pão"] = stock
		sim.new_day()
		assert(s.people.size()==10+maxi(0,stock-20))
	print("OK • limites de imigração, projetos e índices inválidos")
	assert(not Archive.latest())
	assert(Archive.save("manual",original))
	OS.delay_msec(1100)
	assert(Archive.save("rapido",s))
	assert(DirAccess.rename_absolute(Archive.path("rapido"),Archive.path("rapido")+".bak")==OK)
	assert(Archive.latest()=="rapido")
	assert(Archive.resolve("rapido").suffix==".bak")
	var f := FileAccess.open(Archive.path("rapido"),FileAccess.WRITE)
	f.store_32(1)
	f.close()
	assert(Archive.latest()=="rapido" and Archive.restore("rapido")==s)
	assert(DirAccess.copy_absolute(Archive.path("manual"),Archive.path("rapido")+".tmp")==OK)
	assert(Archive.resolve("rapido").suffix==".tmp")
	assert(Archive.save("rapido",s))
	assert(Archive.resolve("rapido").suffix=="" and Archive.restore("rapido")==s)
	var damaged := s.duplicate(true)
	damaged.people[0].home = -1
	assert(not Archive.save("rapido",damaged))
	assert(Archive.restore("rapido")==s)
	assert(Archive.save("auto",s) and Archive.next_auto()==1)
	print("OK • principal, temporário, backup, truncamento, referências e alternância")
	for ticks in [0,35,140]:
		sim = Settlement.new()
		s = sim.s
		assert(sim.construct("house",Vector2(-16,6),0)=="")
		for i in ticks: sim.tick(0.2)
		if ticks==35: assert(s.people[0].cargo)
		if ticks==140: assert(s.buildings[10].progress==1)
		assert(sim.remove_site(10)=="")
		assert(sim.remove_site(10)!="")
		if ticks==35:
			assert(sim.assign(0,5)!="" and s.stock.madeira==88)
			assert(Archive.save("return",s))
			sim = Settlement.new(Archive.restore("return"))
			s = sim.s
		for i in 90: sim.tick(0.2)
		assert(s.stock.madeira==(88 if ticks==140 else 100))
		assert(sim.construct("house",Vector2(-16,6),0)=="" and s.buildings.back().id==11)
	print("OK • cancelamento, devolução em trânsito, demolição e reutilização de lote")
	var game := load("res://scenes/main/main.tscn").instantiate() as Node
	root.add_child(game)
	game.set_process(false)
	for dt: float in [0.1,0.2]:
		game.act("new")
		game.profile.values.auto = 0
		for i in roundi(20/dt): game._process(dt)
		assert(absf(game.sim.s.played-20)<0.0001 and absf(game.auto_timer-20)<0.0001)
		game.change("pause")
		game._process(0.2)
		game.change("")
		game._process(3600)
		assert(absf(game.auto_timer-20)<0.0001)
	game.act("demo")
	game.save("manual")
	assert(Archive.restore("manual")==original and Archive.restore("demo_manual").demo)
	game.ui.speed = 10
	game.profile.values.auto = 1
	game.auto_timer = 59.95
	game._process(0.2)
	assert(Archive.restore("demo_auto").demo and Archive.restore("auto")==s_with_backup())
	print("OK • tempo ativo, pausa, suspensão, 10× e isolamento da demonstração")
	game.change("keys")
	game.act("listen/13")
	var e := InputEventKey.new()
	e.keycode = KEY_H
	e.pressed = true
	game._input(e)
	assert(Bindings.new().command(KEY_H)==KEY_K)
	assert(game.camera.bindings.remap(KEY_P,KEY_H)!="Teclas atualizadas.")
	var legacy := ConfigFile.new()
	legacy.set_value("teclas","K","G")
	assert(legacy.save(Bindings.FILE)==OK)
	var upgraded := Bindings.new()
	assert(upgraded.command(KEY_G)==KEY_K and upgraded.command(KEY_H)==KEY_G)
	game.act("defaults")
	assert(Bindings.new().command(KEY_K)==KEY_K)
	print("OK • remapeamento, conflito e restauração das teclas")
	game.queue_free()
	await create_timer(0.3).timeout
	quit()

func s_with_backup() -> Dictionary:
	return Archive.restore("rapido")
