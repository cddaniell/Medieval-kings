extends Node3D
const Fencer := preload("res://systems/combat/fencer.gd")
const Pose := preload("res://scenes/player/fencing.gd")
var sound := preload("res://scenes/player/duel_audio.gd").new()
var actors: Array[Traveler] = []
var team: Array[Fencer] = []
var active := false
var result := ""
var note := ""
var timer := 0.0
var center: Vector2
var hud := preload("res://scenes/interface/duel_hud.gd").new()
var hidden: Array[Node] = []
var keys: Bindings
var decision := 0.0
var block := false
var exchange := 0
var camera_before: Transform3D
var defending := false
var level := 2
var clock := 0.0

func _ready() -> void:
	add_child(sound)
	var layer := CanvasLayer.new()
	add_child(layer)
	layer.add_child(hud)
	hud.bout = self
	hud.hide()
	hide()

func free_ground(game: Node, p: Vector2) -> bool:
	return not game.sim.routes.blocked(p) and not game.valley.at_trunk(p) and not Land.water(p)

func begin(game: Node) -> void:
	# Look for open ground within loaded sectors, even in a modified village.
	for p in [Vector2(1,13),Vector2(17,17),Vector2(-13,17),Vector2(4,26),Vector2(21,27)]:
		var clear := true
		for dy in range(-3,6):
			for dx in range(-2,3):
				if not free_ground(game,p+Vector2(dx,dy)):
					clear = false
					break
			if not clear: break
		if clear:
			center = p
			active = true
			break
	if not active:
		game.ui.toast("Não há espaço livre para o treino.")
		return
	if actors.is_empty():
		for i in 2:
			var model := Traveler.new(i)
			model.dress(i+1)
			add_child(model)
			actors.append(model)
	var council: Dictionary = game.sim.s.get("council",{})
	level = council.get("level",2)
	if level==5: level = clampi(council.get("planning",2),1,4)
	game.valley.stream(center)
	keys = game.camera.bindings
	hud.keys = keys
	camera_before = game.camera.transform
	for item in [game.ui,game.hero,game.valley.fauna,game.delegation]+game.crowd:
		if item.visible:
			hidden.append(item)
			item.hide()
	show()
	hud.show()
	reset()
	view(game,1.0)

func reset() -> void:
	result = ""
	clock = 0
	timer = 0
	exchange = 0
	decision = 0.7
	block = false
	defending = false
	team.clear()
	for i in 2:
		var dir := Vector2.UP if i==0 else Vector2.DOWN
		team.append(Fencer.new(center-dir*1.45,dir))
		actors[i].reset_motion(i*PI)
		Pose.animate(actors[i],team[i],Vector2.ZERO,0.01)
	hud.queue_redraw()

func leave(game: Node) -> void:
	for item in hidden: item.show()
	hidden.clear()
	sound.stop()
	game.valley.stream(game.camera.focus)
	game.camera.transform = camera_before
	hud.hide()
	hide()
	active = false

func wish() -> Vector2:
	var front := team[0].facing
	return front*(int(keys.held(KEY_W))-int(keys.held(KEY_S)))+front.orthogonal()*(int(keys.held(KEY_A))-int(keys.held(KEY_D)))

func handle(game: Node, event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var key := keys.command(event.keycode)
		if key in [KEY_ESCAPE,KEY_Q,KEY_G]: leave(game)
		elif result and event.keycode==KEY_ENTER:
			reset()
			view(game,1.0)
		elif key==KEY_SPACE: team[0].dodge(wish())
	elif event is InputEventMouseButton:
		if event.button_index==MOUSE_BUTTON_RIGHT: defending = event.pressed
		if event.button_index==MOUSE_BUTTON_LEFT and event.pressed:
			team[0].strike(-1 if keys.held(KEY_A) else 1)

func advance(game: Node, dt: float) -> void:
	if result: return
	var steps := maxi(1,ceili(dt*90))
	for j in steps:
		tick(game,dt/steps)
		if result: break
	view(game,1-exp(-dt*13))
	hud.queue_redraw()

func tick(game: Node, dt: float) -> void:
	clock += dt
	timer -= dt
	decision -= dt
	var enemy := team[1]
	var gap := enemy.pos.distance_to(team[0].pos)
	if decision<=0:
		exchange += 1
		decision = [0.72,0.52,0.31,0.24,0.17][level]+0.07*(exchange%4)
		block = team[0].phase=="cut" and exchange%(level+1)!=0 and enemy.stamina>20
		if level>0 and not block and gap<1.64:
			if enemy.stamina<27: enemy.dodge(-enemy.facing)
			else: enemy.strike(1 if exchange%2 else -1)
	var move := enemy.facing*clampf((gap-1.38)*2.5,-1,1)
	if level==0: move = Vector2.ZERO
	elif gap>1.9: move += enemy.facing.orthogonal()*sin(clock*2)*0.28
	for i in 2:
		var f := team[i]
		var other := team[1-i]
		var next := f.advance(dt,wish() if not i else move,defending if not i else block,other.pos)
		next = center+(next-center).limit_length(3.45)
		var motion := Vector2.ZERO
		if next.distance_to(other.pos)>=1.02 and free_ground(game,next):
			motion = (next-f.pos)/dt
			f.pos = next
		Pose.animate(actors[i],f,motion,dt)
	for i in 2:
		var f := team[i]
		if f.phase!="cut" or f.spent: continue
		var hit := f.impact(team[1-i],Pose.blade(actors[i]),actors[1-i].position)
		if hit:
			sound.contact(hit,actors[1-i].position,f.side)
			note = hit+"   •   "+("Vale" if (i==0)==(hit=="Toque") else "Guarda")
			timer = 0.63
			if team[1-i].health==0: result = "Vitória do vale" if not i else "Vitória da guarda"
			break

func view(game: Node, weight: float) -> void:
	var front := team[0].facing
	var dir := Vector3(front.x,0,front.y)
	var shoulder := dir.cross(Vector3.UP)*-1.36
	var origin := actors[0].position+Vector3.UP*1.37
	var desired := origin-dir*2.54+shoulder+Vector3.UP*0.97
	var eye: Vector3 = game.camera.position.lerp(desired,weight)
	for j in range(1,25):
		var point := origin.lerp(eye,j/24.0)
		if not free_ground(game,Vector2(point.x,point.z)):
			eye = origin.lerp(eye,maxf(0.02,(j-2)/24.0))
			break
	game.camera.position = eye
	game.camera.look_at(origin+dir*1.68+shoulder*0.16-Vector3.UP*0.32)
	actors[0].visible = eye.distance_to(origin)>0.95
