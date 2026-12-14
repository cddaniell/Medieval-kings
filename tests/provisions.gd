extends SceneTree
func _init() -> void:
	var original := Settlement.Food.exercise()
	assert(original.stock["pão"]==5 and original.provisions and original.buildings.back().worker==0)
	var sim := Settlement.new(original.duplicate(true))
	assert(Settlement.Food.report(sim.s,sim.s.buildings.back()).contains("farinha"))
	Ledger.trade(sim.s,"pão",true)
	sim.tick(0.2)
	assert(sim.s.provisions.imported and not sim.s.provisions.resolved)
	var baseline := {}
	for mode in ["perto","longe","rápido","recarregar"]:
		sim = Settlement.new(original.duplicate(true))
		if mode=="longe": sim.s.player = Vector2(-390,-350)
		assert(sim.assign(1,8)=="")
		var loaded := false
		var stride := 10 if mode=="rápido" else 1
		for i in int(1200.0/stride):
			for j in stride:
				sim.tick(0.2)
				if not loaded and mode=="recarregar" and sim.s.people[1].cargo.get("farinha",0)>0:
					assert(Archive.save("bread",sim.s))
					sim = Settlement.new(Archive.restore("bread"))
					loaded = true
		assert(mode!="recarregar" or loaded)
		assert(sim.s.provisions.resolved)
		sim.s.player = original.player
		if not baseline: baseline = sim.s
		else: assert(sim.s==baseline)
	print("OK • missão, importação e recarga com farinha. Mesmo estado após 1200 passos. Pão ",baseline.stock["pão"])
	quit()
