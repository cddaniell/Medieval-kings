extends SceneTree
const Voices = preload("res://systems/population/voices.gd")

func _init() -> void:
	call_deferred("run")

func run() -> void:
	var game := load("res://scenes/main/main.tscn").instantiate() as Node
	root.add_child(game)
	game.set_process(false)
	game.act("demo")
	var s: Dictionary = game.sim.s
	var oven := -1
	for b in s.buildings:
		if b.kind=="oven": oven=b.id
	assert(oven>=0)
	var baker: Dictionary = s.people[0].duplicate(true)
	baker.merge({"job":oven,"task":"collect","state":"A caminho","cargo":{}},true)
	var copy := s.duplicate(true)
	copy.stock["farinha"] = 0
	copy.stock["pão"] = 0
	assert(Voices.reply(baker,copy).contains("Falta farinha"))
	copy.stock["farinha"]=4
	assert(not Voices.reply(baker,copy).contains("Falta"))
	baker.cargo={"farinha":4}
	assert(Voices.reply(baker,copy).contains("4 de farinha"))
	game.act("new")
	s=game.sim.s
	game.camera.overhead=false
	s.player=s.people[0].pos+Vector2(0.65,0)
	game.camera.move(game.sim,game.hero,0,false)
	game.camera.follow(game.sim,game.hero,0,true)
	game._process(.016)
	assert(game.neighbor==0)
	var initial := s.duplicate(true)
	var button := InputEventKey.new()
	button.keycode = KEY_F
	button.pressed = true
	game._input(button)
	assert(game.ui.notice.contains(s.people[0].name))
	assert(s==initial)
	var actor: Traveler = game.crowd[0]
	assert(actor.greeting>0)
	assert(actor.express)
	var closed := false
	for k in 300:
		actor.walk(Vector2.ZERO,1./60)
		if actor.rig.get_bone_pose_scale(actor.joints.Lids).y<.15: closed=true
	assert(closed and actor.greeting==0)
	game.sound.silence()
	await create_timer(.4).timeout
	game.queue_free()
	await process_frame
	print("OK • F, economia preservada, diagnóstico do padeiro, saudação e piscada")
	quit()
