extends SceneTree
const C := Settlement.Charter
const A := Settlement.Army

func _init() -> void:
	var sim := Settlement.new()
	sim.open_council()
	var initial := sim.s.duplicate(true)
	for level in 6:
		var declared := 0
		var duration := 0.0
		var offers := 0
		var honored := 0
		var stock := 0
		var insolvent := 0
		var start := Time.get_ticks_usec()
		for seed_id in 20:
			sim.s = initial.duplicate(true)
			var s := sim.s
			var w: Dictionary = s.council
			w.level = level
			w.seed = 197+seed_id*7831
			var pass_r: Dictionary = w.regions[0]
			C.propose(sim,pass_r,0,0,0,7)
			C.sign_offer(sim,pass_r)
			var pending := false
			for t in 8*1200:
				sim.tick(0.2)
				if w.war and w.war.stage in [4,5]: A.peace(sim)
				if w.war and not pending:
					pending = true
					declared += 1
				if pending and not w.war:
					pending = false
					duration += w.campaigns.back().hours
				if t%50==0:
					for region in w.regions:
						if region.offer:
							offers += 1
							region.offer = {}
			honored += int(not pass_r.treaty and pass_r.trust>48)
			stock += s.stock["pão"]
			insolvent += int(s.coins<=0 or w.regions.any(func(r: Dictionary) -> bool: return r.coins<=0))
			assert(s.coins>=0 and s.bank>=0 and s.stock["pão"]>=0)
		if level==0: assert(declared==0)
		print("%s | 20 | %d | %d | %d | %d | %.2f | %.2f | %.2f"%[C.LEVELS[level],offers,honored,declared,insolvent,stock/20.0,duration/maxi(1,declared),(Time.get_ticks_usec()-start)/192000.0])
	quit()
