class_name ViewRig
extends Camera3D
var bindings := Bindings.new()
var landscape: Valley
var shoulder := false
var overhead := false
var focus := Vector2.ZERO
var distance := 3.88
var altitude := 30.0
var tilt := 1.05
var pitch := 0.065
var vy := 0.0
var jump := 0.0
const WALK := 1.72
const RUN := 4.95
var velocity := Vector2.ZERO

func _ready() -> void:
	fov = 56
	far = 1100
	near = 0.08
	current = true

func title(t: float) -> void:
	position = Vector3(0.32+sin(t*0.08)*0.86,2.4,12.7)
	look_at(Vector3(-2.1,2.8,-6))

func move(sim: Settlement, hero: Traveler, dt: float, enabled: bool) -> void:
	var s := sim.s
	var input := Vector2.ZERO
	var run := bindings.held(KEY_SHIFT)
	if enabled:
		input = Vector2(int(bindings.held(KEY_D))-int(bindings.held(KEY_A)),int(bindings.held(KEY_S))-int(bindings.held(KEY_W))).normalized()
	var dir := input.rotated(-s.yaw)
	var previous: Vector2 = s.player
	hero.crouching = enabled and not overhead and jump==0 and Input.is_key_pressed(KEY_CTRL)
	if overhead:
		focus = (focus+dir*altitude*dt*(1.5 if run else 0.62)).clamp(Vector2(-485,-485),Vector2(485,485))
		velocity = Vector2.ZERO
	else:
		var goal := dir*(1.17 if hero.crouching else (RUN if run else WALK))
		var braking := velocity.dot(goal)<=0.0 or goal.length_squared()<velocity.length_squared()
		var acceleration := 15.7 if braking else (10.5 if run else 7.4)
		if jump>0.0: acceleration = 2.8
		var last := velocity
		velocity = velocity.move_toward(goal,acceleration*dt)
		var step := (velocity+last)*0.5*dt
		var pieces := maxi(1,ceili(step.length()/0.16))
		for i in pieces:
			for axis in 2:
				if step[axis]==0.0: continue
				var next: Vector2 = s.player
				next[axis] += step[axis]/pieces
				if sim.routes.blocked(next) or landscape.at_trunk(next) or landscape.fauna.blocks_step(s.player,next):
					velocity[axis] = 0
				else: s.player = next
		focus = s.player
	vy -= dt*18
	jump = maxf(0,jump+vy*dt)
	if jump==0: vy = 0.0
	hero.position = Land.floor_at(s.player,sim.routes.bridges)+Vector3.UP*jump
	hero.jumping = jump>0.0
	var actual: Vector2 = (s.player-previous)/dt if dt>0 else Vector2.ZERO
	hero.walk(actual,dt,not Land.deck(s.player,sim.routes.bridges))

func follow(sim: Settlement, hero: Traveler, dt: float, instant := false) -> void:
	var angle := tilt if overhead else pitch
	var aim := Land.at(focus) if overhead else hero.position+Vector3.UP*(1.22-hero.duck*0.2)
	var basis_target := Basis(Vector3.UP,sim.s.yaw)*Basis(Vector3.RIGHT,-angle)
	var length := altitude if overhead else distance
	var t := 1.0 if instant else 1.0-exp(-dt*11)
	var desired := aim+basis_target.z*length
	if shoulder and not overhead: desired += basis_target.x*0.53
	var next := position.lerp(desired,t)
	if not overhead:
		# Sweep the actual interpolated arm. A sudden turn must not carry the
		# camera across a corner even when the target position is clear.
		var segment := next-aim
		var span := segment.length()
		if span>length:
			span = length
			next = aim+segment.normalized()*length
		var direction := segment.normalized()
		var steps := ceili(span/0.14)
		for i in range(1,steps+1):
			var sample := aim+direction*minf(i*0.14,span)
			var p := Vector2(sample.x,sample.z)
			if sample.y<Land.height(p)+0.3 or (sim.routes.blocked(p) and not Land.water(p)) or landscape.at_trunk(p):
				next = aim+direction*maxf(0.09,i*0.14-0.27)
				break
	position = next
	basis = basis.slerp(basis_target,t).orthonormalized()
	hero.visible = overhead or position.distance_to(aim)>1.23

func cursor(point: Vector2) -> Vector2:
	var origin := project_ray_origin(point)
	var ray := project_ray_normal(point)
	var p := Vector2.ZERO
	for i in 5:
		var hit := origin+ray*((Land.height(p)-origin.y)/minf(ray.y,-0.05))
		p = Vector2(hit.x,hit.z)
	return p
