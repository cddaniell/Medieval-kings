extends RefCounted
## Ordered, paid segments around the demo, with an eastern arch on the trade route.
const P := Settlement.Walls
const LINES := [
	[-36,41,26,41,2,1,0],
	[26,41,26,0,1,1,0],
	[26,0,26,-28,2,1,0],
	[26,-28,19,-36,1,1,0],
	[19,-36,-26,-36,2,1,0],
	[-26,-36,-39,-19,1,1,1],
	[-39,-19,-39,26,1,1,-1],
	[-39,26,-36,41,1,1,0]
]

static func plan(line: Array) -> Dictionary:
	return P.design(Vector2(line[0],line[1]),Vector2(line[2],line[3]),line[4],line[5],line[6])

static func ready() -> Settlement:
	var sim := Settlement.new(preload("res://systems/simulation/showcase.gd").village())
	sim.open_council()
	for i in 2400: sim.tick(0.2)
	sim.s.demo = true
	return sim

static func village() -> Dictionary:
	var sim := ready()
	for line in LINES:
		var error := P.place(sim,plan(line))
		if error:
			push_error(error)
			return {}
	return sim.s
