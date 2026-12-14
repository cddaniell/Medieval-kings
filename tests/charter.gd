extends SceneTree
const C := Settlement.Charter
const A := Settlement.Army
func hours(sim: Settlement,n: int) -> void:
	for i in n*50: sim.tick(0.2)

func money(s: Dictionary) -> int:
	var total: int = s.bank+s.coins
	for r in s.council.regions:
		total += r.coins+r.get("wages",0)+r.treaty.get("escrow",0)
	for c in s.people: total += c.get("purse",0)
	return total

func checkpoint(s: Dictionary) -> void:
	assert(Archive.save("stage",s))
	assert(Archive.restore("stage")==s)

func _init() -> void:
	var legacy := Archive.read("res://tests/fixtures/0.2.0.km")
	assert(legacy.people.size()==28 and not legacy.has("council"))
	var restored := Settlement.new(legacy)
	assert(restored.expand()=="")
	restored.open_council()
	assert(legacy.expanded and not legacy.council.army and not legacy.council.war)
	checkpoint(legacy)
	print("OK • salvamento 0.2.0, expansão da Margem e ativação sem guerra")
	var sim := Settlement.new()
	sim.open_council()
	var s := sim.s
	var w: Dictionary = s.council
	var r: Dictionary = w.regions[0]
	var funds := money(s)
	C.propose(sim,r,1,1,2,6)
	assert(r.offer.qty>1)
	checkpoint(s)
	C.sign_offer(sim,r)
	assert(r.treaty.left==6 and r.vassal and C.toll(r)==0)
	assert(A.declare(sim,r,0)!="" and not w.war)
	s.stock["pão"] = 0
	sim.new_day()
	assert(r.treaty.late==1)
	checkpoint(s)
	s.stock["pão"] = 100
	sim.new_day()
	assert(r.treaty.late==0 and r.treaty.delivered>0)
	for i in 4: sim.new_day()
	assert(not r.treaty and money(s)==funds)
	assert(sim.construct("hall",Vector2(19,-22),0)=="")
	hours(sim,5)
	C.propose(sim,r,3,0,0,4)
	C.sign_offer(sim,r)
	assert(r.treaty.escrow==360)
	checkpoint(s)
	for i in 4: sim.new_day()
	assert(money(s)==funds and r.lord==-1)
	print("Contraproposta, atrasos, quitação, título e conservação de cobre OK")
	for n in [2,8]:
		sim = Settlement.new()
		sim.open_council()
		s = sim.s
		w = s.council
		r = w.regions[0]
		funds = money(s)
		A.gather(sim,n,1)
		assert(w.army.size()==n and sim.assign(1,5)!="")
		A.declare(sim,r,0)
		hours(sim,5)
		assert(w.war.stage==1 and Archive.save("march",s))
		var copy := Settlement.new(Archive.restore("march"))
		hours(sim,10)
		hours(copy,10)
		assert(s==copy.s and w.war.stage==(4 if n>4 else 5))
		assert(r.lord==0 and money(s)==funds)
		checkpoint(s)
		A.peace(sim)
		hours(sim,10)
		assert(r.lord==(-1 if n>4 else 0) and not w.war and not w.army and money(s)==funds)
		print("Marcha, recarga, desfecho, paz e retorno • ",w.campaigns[0].outcome)
	for lv in 6:
		sim = Settlement.new()
		sim.open_council(lv)
		w = sim.s.council
		r = w.regions[0]
		C.propose(sim,r,0,0,0,12)
		C.sign_offer(sim,r)
		for i in 6: sim.new_day()
		if lv==0:
			assert(not w.war)
			A.gather(sim,4,0)
			assert(not w.army)
		else:
			if not w.war:
				# A fresh grievance at the next decision, with known adequate reserves.
				w.regions[1].trust = 0
				w.regions[1].stores = 70
				for i in 2: sim.new_day()
			assert(w.war and w.war.incoming)
	print("Seis perfis • modo pacífico e iniciativa rival OK")
	sim = Settlement.new()
	sim.open_council(2)
	w = sim.s.council
	r = w.regions[0]
	A.gather(sim,7,0)
	A.declare(sim,r,0)
	for t in 760:
		sim.tick(0.2)
		if w.war.stage==3: break
	assert(w.war.stage==3)
	checkpoint(sim.s)
	hours(sim,5)
	assert(r.control==-1)
	A.order_home(sim,"Retirada")
	hours(sim,6)
	assert(r.lord==0 and r.control==0 and not w.army)
	var ally: Dictionary = w.regions[2]
	ally.trust = 66
	C.propose(sim,ally,4,7,2,6)
	C.sign_offer(sim,ally)
	A.declare(sim,w.regions[1],1,true)
	assert(w.war.ally>0 and w.war.incoming)
	print("OK • confronto, retirada, devolução de controle e apoio de aliado")
	quit()
