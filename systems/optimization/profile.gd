class_name Profile
extends RefCounted
const CONFIG := "user://options.cfg"
const NAMES := ["Ultra Performance","Low","Balanced","High","Cinematic Ultra","Potato Mode"]
const Surface := preload("res://scenes/world/surface_library.gd")
const STEPS := {"fov":[48,56,64,72],"scale":[0.65,0.75,0.9,1.,1.15],"climate":[0,1,2,3],"limit":[0,30,60,90,120],"crowd":[24,40,80,120,200,300],"lod":[0.66,1.0,1.4,2.5,4.0],"range":[200,280,350,400,480,750],"size":[0,1280,1600,1920,2560]}
static func recommended() -> int:
	var adapter := RenderingServer.get_video_adapter_name().to_lower()
	if "llvmpipe" in adapter or "uhd" in adapter: return 0
	if "intel" in adapter or "vega" in adapter: return 1
	if "rtx" in adapter or "rx 6" in adapter: return 3
	return 2
var values := {"fov":56,"shoulder":false,"scale":1.0,"climate":0,"limit":0,"crowd":300,"lod":1.4,"range":480,"size":0,"surface":true,"ripples":true,"reflection":true,"particles":true,"grade":true,"vsync":true,"quality":2,"grass":true,"shadow":68,"aa":false,"fullscreen":false,"auto":5,"audio":true}
var save_ms := 0
var load_ms := 0
var startup_ms := 0
var shown := false

func _init() -> void:
	var config := ConfigFile.new()
	if config.load(CONFIG)==OK:
		for key in values: values[key] = config.get_value("video",key,values[key])

func change(key: String) -> void:
	if key=="quality":
		values.quality = (values.quality+1)%NAMES.size()
		var q := tier()
		var minimal: bool = values.quality==5
		values.shadow = [0,32,68,90,120][q]
		values.grass = q>0
		values.aa = q>=3
		values.scale = 0.65 if minimal else [0.75,0.9,1.0,1.0,1.15][q]
		values.lod = [4.0,2.5,1.4,1.0,0.66][q]
		values.crowd = 24 if minimal else [40,80,300,300,300][q]
		values.range = 200 if minimal else [280,350,400,480,750][q]
		values.surface = q>=2
		values.ripples = q>=2
		values.reflection = q>=1
		values.particles = q>=1
		values.grade = q>=1
	elif STEPS.has(key):
		var opts: Array = STEPS[key]
		values[key] = opts[(opts.find(values[key])+1)%opts.size()]
	elif key=="auto": values.auto = {0:2,2:5,5:10,10:0}[values.auto]
	elif key=="shadow": values.shadow = {0:32,32:68,68:120,90:120,120:0}[values.shadow]
	else: values[key] = not values[key]
	var config := ConfigFile.new()
	for k in values: config.set_value("video",k,values[k])
	config.save(CONFIG)

# Preserve the numeric IDs in existing options.cfg files.
func tier() -> int:
	return 0 if values.quality==5 else clampi(values.quality,0,4)

func apply(valley: Valley) -> void:
	var level := tier()
	var camera := valley.get_viewport().get_camera_3d() as ViewRig
	if camera:
		camera.fov = values.fov
		camera.shoulder = values.shoulder
	AudioServer.set_bus_mute(0,not values.audio)
	valley.light.shadow_enabled = values.shadow>0
	valley.light.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS if level>=3 else DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	valley.light.directional_shadow_blend_splits = level>=2
	valley.light.directional_shadow_max_distance = maxf(1,values.shadow)
	if valley.grass!=values.grass or valley.tier!=level:
		valley.tier = level
		valley.grass = values.grass
		valley.refresh()
	valley.ground.quality(level)
	valley.fauna.quality = level
	valley.atmosphere.set_shader_parameter("detail",float(level>=2))
	if Craft.pigments: Craft.pigments.set_shader_parameter("detail",0.74+level*0.13)
	var view := valley.get_viewport()
	view.mesh_lod_threshold = values.lod
	Surface.soil(valley.ground._soil,values.surface)
	if Craft.pigments: Surface.pigment(Craft.pigments,values.surface)
	valley.weather.mode = values.climate
	valley.weather.particles = values.particles
	valley.env.adjustment_enabled = values.grade
	valley.ground._water.set_shader_parameter("ripples",values.ripples)
	valley.ground._water.set_shader_parameter("reflection",values.reflection)
	if view.get_camera_3d(): view.get_camera_3d().far = values.range
	Engine.max_fps = values.limit
	view.scaling_3d_scale = values.scale
	valley.get_viewport().msaa_3d = Viewport.MSAA_2X if values.aa else Viewport.MSAA_DISABLED
	if DisplayServer.get_name()!="headless":
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if values.fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)
		if not values.fullscreen and values["size"]>0: DisplayServer.window_set_size(Vector2i(values["size"],values["size"]*9/16))
		var sync_mode := DisplayServer.VSYNC_ENABLED if values.vsync else DisplayServer.VSYNC_DISABLED
		if DisplayServer.window_get_vsync_mode()!=sync_mode: DisplayServer.window_set_vsync_mode(sync_mode)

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
