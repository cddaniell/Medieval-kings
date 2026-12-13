class_name ViewRig
extends Camera3D
var bindings := Bindings.new()
var landscape: Valley
var overhead := false
var focus := Vector2.ZERO
var distance := 5.2
var altitude := 30.0
var pitch := 0.16
var vy := 0.0
var jump := 0.0

func _ready() -> void:
	fov = 60
	far = 1100
	near = 0.08
	current = true

func title(t: float) -> void:
	position = Vector3(-2.9+sin(t*0.08)*1.6,3.3,12.3)
	look_at(Vector3(0,2.33,-6))

func move(sim: Settlement, hero: Traveler, dt: float, enabled: bool) -> void:
	var s := sim.s
	var input := Vector2.ZERO
	var run := bindings.held(KEY_SHIFT)
	if enabled:
		input = Vector2(int(bindings.held(KEY_D))-int(bindings.held(KEY_A)),int(bindings.held(KEY_S))-int(bindings.held(KEY_W))).normalized()
	var dir := input.rotated(-s.yaw)
	if overhead:
		focus = (focus+dir*altitude*dt*(1.5 if run else 0.62)).clamp(Vector2(-485,-485),Vector2(485,485))
		dir = Vector2.ZERO
	else:
		var step := dir*dt*(6.8 if run else 3.7)
		for part in [Vector2(step.x,0),Vector2(0,step.y)]:
			if not sim.routes.blocked(s.player+part) and not landscape.at_trunk(s.player+part): s.player += part
		focus = s.player
	vy -= dt*18
	jump = maxf(0,jump+vy*dt)
	if jump==0: vy = 0.0
	hero.position = Land.floor_at(s.player,sim.routes.bridges)+Vector3.UP*jump
	hero.walk(dir,dt,run)

func follow(sim: Settlement, hero: Traveler, dt: float, instant := false) -> void:
	var angle := 1.05 if overhead else pitch
	var aim := Land.at(focus) if overhead else hero.position+Vector3.UP*1.37
	var basis_target := Basis(Vector3.UP,sim.s.yaw)*Basis(Vector3.RIGHT,-angle)
	var length := altitude if overhead else distance
	if not overhead:
		for i in range(1,ceili(length*5)):
			var sample := aim+basis_target.z*i*0.2
			var p := Vector2(sample.x,sample.z)
			if sample.y<Land.height(p)+0.3 or (sim.routes.blocked(p) and not Land.water(p)):
				length = maxf(0.5,i*0.2-0.27)
				break
	var t := 1.0 if instant else 1.0-exp(-dt*11)
	position = position.lerp(aim+basis_target.z*length,t)
	basis = basis.slerp(basis_target,t).orthonormalized()
	hero.visible = overhead or length>1.23

func cursor(point: Vector2) -> Vector2:
	var origin := project_ray_origin(point)
	var ray := project_ray_normal(point)
	var p := Vector2.ZERO
	for i in 5:
		var hit := origin+ray*((Land.height(p)-origin.y)/minf(ray.y,-0.05))
		p = Vector2(hit.x,hit.z)
	return p
