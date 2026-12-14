extends SceneTree
const Castle := preload("res://systems/simulation/citadel.gd")
func _init() -> void:
	var sim := Castle.ready()
	var materials: Dictionary = sim.s.stock.duplicate()
	var s := sim.s
	for line in Castle.LINES:
		var w := Castle.plan(line)
		var error := Settlement.Walls.place(sim,w)
		assert(not error,error)
		for k in Settlement.Walls.bill(w): materials[k] -= Settlement.Walls.bill(w)[k]
	assert(s.stock==materials and s.ramparts.size()==8)
	assert(Archive.valid(s))
	var w: Dictionary = sim.s.council
	var spaces := Settlement.Army.muster(sim.routes,50)
	assert(spaces.size()==50)
	for p in spaces: assert(spaces.count(p)==1 and not sim.routes.blocked(p))
	Settlement.Army.gather(sim,12,6)
	assert(w.army.size()==12)
	Settlement.Army.declare(sim,w.regions[0],0)
	for i in 900: sim.tick(0.2)
	assert(w.war.stage==4)
	var occupied := {}
	for id in w.army:
		var point: Vector2 = s.people[id].pos
		assert(point.x>Land.RIVER+11 and point==s.people[id].target)
		assert(not occupied.has(point))
		occupied[point] = id
	Settlement.Army.peace(sim)
	for i in 600: sim.tick(0.2)
	assert(w.regions[0].lord==-1 and w.army.is_empty())
	print("OK cidadela 8 trechos, saldo, 12 convocados, passagem e cessão")
	quit()
