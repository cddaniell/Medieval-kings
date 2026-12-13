class_name Land
extends RefCounted

const EDGE := 500.0
const RIVER := 38.0
const HALF := 5.0
const CROSSING := -14.0

static func height(p: Vector2) -> float:
	var x := p.x
	var z := p.y
	var range_factor := smoothstep(18,115,p.length())
	var hills := (sin(x*0.039+z*0.015)*4 + cos(z*0.062)*3 + 7.0)*range_factor
	var bank := smoothstep(4,10,absf(x-RIVER))
	hills *= smoothstep(10,45,absf(x-RIVER))
	return lerpf(-1.3,hills+0.22*sin(x*0.19)*cos(z*0.16),bank)

static func at(p: Vector2) -> Vector3:
	return Vector3(p.x,height(p),p.y)

static func path_x(z: float) -> float:
	return 1.7*sin(z*0.17) - 4.0*smoothstep(8,32,-z)

static func road(p: Vector2) -> bool:
	return absf(p.x-path_x(p.y)) < 2.1 or (p.x > -6 and absf(p.y-CROSSING)<1.6)

static func field(p: Vector2) -> bool:
	return p.x < -13 and p.x > -35 and p.y > -24 and p.y < -4

static func water(p: Vector2) -> bool:
	return absf(p.x-RIVER) < HALF+1

static func deck(p: Vector2, bridges: Array) -> bool:
	if absf(p.x-RIVER)>9: return false
	for z in bridges:
		if absf(z-p.y)<1.45: return true
	return false

static func floor_at(p: Vector2, bridges: Array) -> Vector3:
	if deck(p,bridges): return Vector3(p.x,0.36,p.y)
	return at(p)
