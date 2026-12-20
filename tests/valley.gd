extends SceneTree
## Fixture gravada com F5 pelo executável 0.1.0 sob Wine.
func _init() -> void:
	call_deferred("run")

func run() -> void:
	root.size = Vector2i(1280,720)
	var game := load("res://scenes/main/main.tscn").instantiate() as Node
	root.add_child(game)
	var old := Archive.read("res://tests/fixtures/0.1.0.km")
	assert(not old.is_empty() and old.people.size()==10)
	game.start(old.duplicate(true))
	assert(game.sim.s==old)
	game.save("compat")
	assert(Archive.restore("compat")==old)
	print("Partida 0.1.0 preservada na leitura e regravação. Dia ",old.day," • ",old.people.size()," moradores.")
	game.act("demo")
	var state: Dictionary = game.sim.s
	assert(state.day==5 and state.people.size()==28 and state.counts.house==5)
	assert(state.counts.size()==Catalog.ITEMS.size())
	var posts := {}
	for building in state.buildings:
		assert(building.progress==1.0)
		if building.worker>=0:
			assert(state.people[building.worker].job==building.id and building.total>0)
			posts[building.kind] = building.worker
	assert(posts.size()==Catalog.JOBS.size())
	assert(game.hero.rig.get_bone_count()==26 and game.crowd.size()==28)
	for person in game.crowd: assert(person.rig.get_bone_count()==23)
	var species := {}
	for animal in game.valley.fauna.flock: species[animal.species] = true
	assert(species.size()==13 and game.valley.fauna.flock.size()==28)
	assert(game.valley.structures.size()==state.buildings.size())
	var event := InputEventKey.new()
	event.pressed = true
	event.keycode = KEY_F2
	game._input(event)
	assert(game.ui.hide_interface)
	game._input(event)
	assert(not game.ui.hide_interface)
	var snapshot := state.duplicate(true)
	for i in 6:
		game.act("set/quality")
		var tier: int = game.profile.tier()
		assert(game.valley.tier==tier and game.valley.fauna.quality==tier)
		assert(Profile.new().values.quality==game.profile.values.quality)
		game.valley.stream(Vector2(420,400))
		game.valley.stream(Vector2.ZERO)
		assert(not game.valley.active.is_empty())
		assert(state==snapshot)
	for season in [1,2,3,0]:
		state.season = season
		game._process(0.0)
		assert(game.valley.ground._season==season and game.valley.grove._last_season==season)
	assert(state==snapshot)
	game.valley.sun(21.0)
	assert(game.valley.lamps[0].visible)
	game.valley.sun(9.0)
	assert(not game.valley.lamps[0].visible)
	game.save("village")
	game.restore("village")
	assert(game.sim.s==snapshot)
	print("Vila dia 5 • ",posts.size()," ofícios ativos • ",state.people.size()," pessoas • ",state.buildings.size()," construções • ",species.size()," espécies.")
	game.queue_free()
	await create_timer(0.35).timeout
	print("OK • esqueletos, seis perfis, F2, setores, estações, lanternas e restauração da vila.")
	quit()
