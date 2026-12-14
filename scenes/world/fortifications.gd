extends Node3D
const Plan := preload("res://systems/construction/ramparts.gd")
const Mason := preload("res://scenes/world/curtain.gd")
var models := []
var selection := 0
var tier := 0
var bend := 0
var anchor := Vector2.INF
var current := {}
var reason := ""
var end := Vector2.ZERO
var confirm := false
var gates := {}
var operating := false
var projected := PackedVector2Array()


func reset() -> void:
	for m in models: m.queue_free()
	models.clear()
	cancel()

func cancel() -> void:
	operating = false
	gates.clear()
	current = {}
	anchor = Vector2.INF
	confirm = false
	projected.clear()

func sync_walls(valley: Valley,s: Dictionary) -> void:
	var list: Array = s.get("ramparts",[])
	for i in mini(list.size(),models.size()):
		if list[i].type==2: models[i].get_child(0).close(list[i].get("closed",false))
	if models.size()==list.size(): return
	while models.size()>list.size(): models.pop_back().queue_free()
	while models.size()<list.size():
		var w: Dictionary = list[models.size()]
		var g := Mason.new()
		var mesh := g.build(w)
		var model := MeshInstance3D.new()
		model.mesh = mesh
		add_child(model)
		model.visibility_range_end = 340
		if w.type==2:
			var leaves := preload("res://scenes/world/gate.gd").new()
			model.add_child(leaves)
			leaves.create(w)
		models.append(model)
	valley.clear_walls(list)

func aim(game,p: Vector2) -> void:
	var view: ViewRig = game.camera
	var sim: Settlement = game.sim
	end = Plan.snap_to(sim.s.get("ramparts",[]),view.cursor(p))
	var ghost: MeshInstance3D = game.preview
	ghost.transform = Transform3D.IDENTITY
	ghost.visible = not confirm and p.y>65 and p.y<game.ui.size.y-161
	projected.clear()
	if operating:
		gates.clear()
		ghost.visible = false
		var list: Array = sim.s.get("ramparts",[])
		for i in list.size():
			if list[i].type!=2: continue
			var pos := Land.at(Plan.point(list[i],0.5))+Vector3.UP*3.8
			if view.is_position_behind(pos): continue
			var at := view.unproject_position(pos)
			if at.y>88 and at.y<game.ui.size.y-186: gates[i] = at
		return
	if anchor==Vector2.INF:
		if current.is_empty():
			var peg := Craft.new()
			peg.pole(Vector3.UP*1.5,0.28,0.15,3.0,Craft.GOLD)
			ghost.mesh = peg.mesh()
			current = {"peg":true}
		ghost.position = Land.at(end)
		game.tint.albedo_color = Color("fff2b7cf")
		return
	var w := Plan.design(anchor,end,selection,tier,bend)
	reason = Plan.reason(sim,w)
	if w!=current:
		current = w
		ghost.mesh = Mason.new().build(w,true) if Plan.valid(w) else null
	game.tint.albedo_color = Color("ff6347ac") if reason else Color("e5ffdcc9")
	for i in 25:
		var at := Land.at(Plan.point(w,i/24.0))
		if not view.is_position_behind(at): projected.append(view.unproject_position(at))

func place(game,p: Vector2) -> void:
	if operating or confirm or p.y>=game.ui.size.y-161: return
	aim(game,p)
	if anchor!=Vector2.INF:
		var error := Plan.place(game.sim,current)
		if error:
			game.ui.toast(error)
			return
		if selection==2: selection = 0
	anchor = end
	current = {}

func act(game,key: String) -> void:
	if key.begins_with("toggle"):
		game.ui.toast(Plan.toggle(game.sim,key.trim_prefix("toggle").to_int()))
		return
	if key=="operate":
		var enabled := not operating
		cancel()
		operating = enabled
		return
	if operating: cancel()
	if key!="remove": confirm = false
	match key:
		"0","1","2":
			selection = key.to_int()
			if selection==2: bend = 0
		"lower": tier = maxi(0,tier-1)
		"raise": tier = mini(2,tier+1)
		"left","right":
			if selection!=2: bend = clampi(bend+(-1 if key=="left" else 1),-2,2)
		"cut": cancel()
		"remove":
			if not confirm: confirm = true
			else:
				cancel()
				game.ui.toast(Plan.undo(game.sim))
