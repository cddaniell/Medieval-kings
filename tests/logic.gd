extends SceneTree
func _init() -> void:
	var sim := Settlement.new()
	var s := sim.s
	assert(s.people.size()==10)
	assert(sim.construct("house",Vector2(-16,6),0)=="")
	assert(s.stock.madeira==88)
	assert(sim.construct("house",Vector2(-16,6),0)!="")
	assert(sim.assign(1,5)=="")
	assert(sim.assign(2,5)!="")
	for i in 30: sim.tick(0.2)
	assert(Archive.save("teste",s))
	var restored := Settlement.new(Archive.restore("teste"))
	for i in 240:
		sim.tick(0.2)
		restored.tick(0.2)
	assert(s==restored.s)
	assert(s.buildings.back().progress==1)
	assert(s.stock.madeira>88)
	print("Casa, reserva, trabalho, entrega e retomada OK ",s.stock)
	var coins: int = s.coins+s.bank
	for i in 5:
		Ledger.trade(s,"pão",false)
		Ledger.trade(s,"pão",true)
	assert(s.coins+s.bank==coins)
	assert(Archive.save("teste",s))
	var f := FileAccess.open(Archive.path("teste"),FileAccess.WRITE)
	f.store_32(1)
	f.close()
	assert(Archive.restore("teste").hour<s.hour)
	for n in [10,50,100,500,1000,5000,10000]:
		var pop := Settlement.new()
		for i in range(10,n): pop.s.people.append(Work.citizen(i,0))
		var start := Time.get_ticks_usec()
		for i in 50: pop.tick(0.2)
		print(n," moradores / média em 50 ticks (µs): ",(Time.get_ticks_usec()-start)/50.0)
	quit()
