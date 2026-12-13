class_name Profile
extends RefCounted
const CONFIG := "user://options.cfg"
var values := {"grass":true,"shadow":68,"aa":true,"fullscreen":false,"auto":5,"audio":true}
var save_ms := 0
var load_ms := 0
var startup_ms := 0
var shown := false

func _init() -> void:
	var config := ConfigFile.new()
	if config.load(CONFIG)==OK:
		for key in values: values[key] = config.get_value("video",key,values[key])

func change(key: String) -> void:
	if key=="auto": values.auto = {0:2,2:5,5:10,10:0}[values.auto]
	elif key=="shadow": values.shadow = {0:32,32:68,68:120,120:0}[values.shadow]
	else: values[key] = not values[key]
	var config := ConfigFile.new()
	for k in values: config.set_value("video",k,values[k])
	config.save(CONFIG)

func apply(valley: Valley) -> void:
	AudioServer.set_bus_mute(0,not values.audio)
	valley.light.shadow_enabled = values.shadow>0
	valley.light.directional_shadow_max_distance = maxf(1,values.shadow)
	if valley.grass!=values.grass:
		valley.grass = values.grass
		for node in valley.active.values(): node.queue_free()
		valley.active.clear()
		valley.previous = Vector2i(999,999)
	valley.get_viewport().msaa_3d = Viewport.MSAA_2X if values.aa else Viewport.MSAA_DISABLED
	if DisplayServer.get_name()!="headless":
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if values.fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)

func report(sim: Settlement, visible: int, cells: int, viewport: Viewport) -> String:
	var gpu := RenderingServer.viewport_get_measured_render_time_gpu(viewport.get_viewport_rid())
	return "\n".join([
		"DIAGNÓSTICO     •     %d FPS"%Engine.get_frames_per_second(),
		"CPU (processo)   %.2f ms"%(Performance.get_monitor(Performance.TIME_PROCESS)*1000),
		"GPU   "+("%.2f ms"%gpu if gpu>0 else "indisponível"),
		"Memória estática   %.1f MiB"%(OS.get_static_memory_usage()/1048576.0),
		"Moradores   %d    •    Ativos 3D   %d"%[sim.s.people.size(),visible],
		"Objetos   %d    •    Chamadas   %d"%[Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME),Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)],
		"Simulação   %d µs"%sim.elapsed_us,
		"Navegação   %d µs"%sim.routes.usec,
		"Início   %d ms   •   Setores   %d"%[startup_ms,cells],
		"Salvar   %d ms   •   Ler   %d ms"%[save_ms,load_ms]
	])
