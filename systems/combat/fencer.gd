extends RefCounted
## One exchange. Resolve contact separately so both poses are current.
var pos: Vector2
var facing: Vector2
var velocity := Vector2.ZERO
var stamina := 100.0
var health := 100
var phase := "idle"
var elapsed := 0.0
var side := 1
var spent := false
var shield := 0.0
var evade := Vector2.ZERO
const WIND := 0.34
const END := 0.55
const RECOVER := 0.94

func _init(p: Vector2, direction: Vector2) -> void:
	pos = p
	facing = direction

func strike(direction: int) -> void:
	if phase!="idle" or stamina<24: return
	side = direction
	phase = "cut"
	spent = false
	stamina -= 24
	elapsed = 0

func dodge(direction: Vector2) -> void:
	if phase!="idle" or stamina<31: return
	phase = "step"
	evade = direction.normalized() if direction.length_squared()>0 else -facing
	stamina -= 31
	elapsed = 0

func advance(dt: float, wish: Vector2, defend: bool, target: Vector2) -> Vector2:
	elapsed += dt
	if (phase=="cut" and elapsed>=RECOVER) or (phase=="step" and elapsed>=0.48) or (phase=="hit" and elapsed>=0.39):
		phase = "idle"
	if phase in ["idle","guard"]:
		phase = "guard" if defend and stamina>=14 else "idle"
		if phase=="idle": stamina = minf(100,stamina+17*dt)
		facing = facing.rotated(clampf(facing.angle_to(target-pos),-5*dt,5*dt))
	shield = move_toward(shield,float(phase=="guard"),dt*8)
	var goal := wish.limit_length()*1.95
	match phase:
		"guard": goal *= 0.48
		"cut": goal = facing*(1.12 if elapsed>=0.24 and elapsed<0.44 else 0.0)
		"step": goal = evade*4.9*sin(PI*minf(1,elapsed/0.36))
		"hit": goal = -facing*maxf(0,1.9-elapsed*9)
	velocity = velocity.move_toward(goal,dt*(45 if phase=="step" else 17))
	return pos+velocity*dt

func impact(other, blade: PackedVector3Array, base: Vector3) -> String:
	if phase!="cut" or spent or elapsed<WIND or elapsed>END: return ""
	var axis := Vector3.UP
	var pair := Geometry3D.get_closest_points_between_segments(blade[0],blade[1],base+axis*0.62,base+axis*1.42)
	if pair[0].distance_to(pair[1])>0.30: return ""
	spent = true
	if other.phase=="guard" and other.shield>=0.7 and other.facing.dot(other.pos.direction_to(pos))>0.42:
		other.stamina -= 14
		return "Bloqueio"
	other.health = maxi(0,other.health-25)
	other.phase = "hit"
	other.elapsed = 0
	return "Toque"
