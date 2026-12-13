extends SceneTree
var sim := Settlement.new()
func advance(seconds: int) -> void:
	for i in seconds*5: sim.tick(0.2)
func place(kind: String, pos: Vector2, worker := -1) -> void:
	var reason := sim.construct(kind,pos,0)
	if reason:
		printerr(kind," ",pos," ",reason)
		quit(1)
		assert(false)
	var b: Dictionary = sim.s.buildings.back()
	advance(58)
	assert(b.progress==1)
	if worker>=0: assert(sim.assign(worker,b.id)=="")
func _init() -> void:
	var s := sim.s
	assert(sim.assign(0,5)=="")
	assert(sim.assign(1,8)=="")
	place("farm",Vector2(-21,-7),2)
	place("oven",Vector2(-16,6),3)
	place("quarry",Vector2(17,10),4)
	place("saw",Vector2(18,-2),5)
	place("hall",Vector2(19,-22))
	assert(sim.expand()=="")
	place("road",Vector2(-11,-8))
	place("bridge",Vector2(38,6))
	assert(sim.routes.bridges.size()==2)
	place("house",Vector2(54,3))
	assert(Ledger.trade(s,"pão",false)=="Venda concluída.")
	for p in [Vector2(-16,17),Vector2(-16,28),Vector2(-27,18),Vector2(-27,7),Vector2(18,22),Vector2(4,30),Vector2(14,33)]:
		place("house",p)
	for day in 25:
		advance(240)
		for amount in s.stock.values(): assert(amount>=0 and amount<=500)
		assert(s.coins+s.bank==7000)
		for c in s.people:
			if c.job>=0: assert(s.buildings[c.job].worker==c.id)
		print("Dia ",s.day,"   moradores ",s.people.size(),"   pão ",s.stock["pão"],"   ânimo ",s.mood)
	assert(s.won and s.people.size()==50)
	for c in s.people:
		assert(c.state!="Sem acesso")
	print("Aldeia alcançada. ",s.counts)
	quit()
