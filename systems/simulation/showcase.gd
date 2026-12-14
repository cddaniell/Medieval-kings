extends RefCounted
## Rehearse legal construction orders, using the same time, workers and
## inventory as a normal campaign. No bundled player save needs migration.
const PROJECTS := [
	["farm",-21,-7,2,0.9],["oven",-16,6,3,1.32],
	["quarry",17,10,4,-1.48],["saw",18,-2,5,-1.15],
	["hall",19,-22,-1,-0.63],["well",-13,-2,-1,0.0],
	["house",-16,17,-1,0.26],["house",-16,28,-1,2.74],
	["house",-27,18,-1,1.2],["house",-27,7,-1,0.62],
	["house",18,22,-1,-1.16],["barn",4,30,-1,-2.61],
	["store",14,33,-1,3.14],["road",-11,-8,-1,0.]
]

static func village() -> Dictionary:
	var sim := Settlement.new()
	sim.assign(0,5)
	sim.assign(1,8)
	for project in PROJECTS:
		var pos := Vector2(project[1],project[2])
		var error := sim.construct(project[0],pos,project[4])
		if error:
			push_error("Ordem de construção em %s falhou. %s"%[pos,error])
			return {}
		var b: Dictionary = sim.s.buildings.back()
		for i in 300:
			sim.tick(0.2)
		if b.progress!=1.0 or (project[3]>=0 and sim.assign(project[3],b.id)!=""):
			push_error("A obra %s não foi atendida."%b.kind)
			return {}
	# Resume on the following morning, in the first season.
	for i in 600: sim.tick(0.2)
	return sim.s
