class_name Routes
extends RefCounted
## One grid for a valley. Only completed crossings connect banks.
var grid := AStarGrid2D.new()
var bridges := []
var obstacles := {}
var roads := []
var usec := 0

func _init() -> void:
	grid.region = Rect2i(-500,-500,1001,1001)
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	grid.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	grid.update()
	grid.fill_solid_region(Rect2i(33,-500,11,1001))

func add(b: Dictionary) -> void:
	var p: Vector2 = b.pos
	if b.kind == "bridge":
		if b.progress >= 1:
			bridges.append(p.y)
			grid.fill_solid_region(Rect2i(33,roundi(p.y)-1,11,3),false)
		return
	if b.kind == "road":
		roads.append(b)
		return
	var r := float(Catalog.ITEMS[b.kind][1])-0.45
	for x in range(floori(p.x-r),ceili(p.x+r)+1):
		for y in range(floori(p.y-r),ceili(p.y+r)+1):
			if p.distance_to(Vector2(x,y))<r:
				grid.set_point_solid(Vector2i(x,y))
	for x in range(floori((p.x-r)/10),floori((p.x+r)/10)+1):
		for z in range(floori((p.y-r)/10),floori((p.y+r)/10)+1):
			var key := Vector2i(x,z)
			if not obstacles.has(key): obstacles[key] = []
			obstacles[key].append([p,r])

func blocked(p: Vector2) -> bool:
	if maxf(absf(p.x),absf(p.y))>499: return true
	if Land.water(p) and not Land.deck(p,bridges): return true
	for pair in obstacles.get(Vector2i((p/10).floor()),[]):
		if p.distance_to(pair[0])<pair[1]: return true
	return false

func on_road(p: Vector2) -> bool:
	if Land.road(p): return true
	for b in roads:
		var d := (p-Vector2(b.pos)).rotated(b.yaw).abs()
		if d.x<1.2 and d.y<2.6: return true
	return false

func route(a: Vector2, b: Vector2) -> PackedVector2Array:
	var start := Time.get_ticks_usec()
	var src := Vector2i(a.round())
	var dst := Vector2i(b.round())
	if grid.is_point_solid(src) or grid.is_point_solid(dst): return PackedVector2Array()
	var path := grid.get_point_path(src,dst)
	usec += Time.get_ticks_usec()-start
	return path
