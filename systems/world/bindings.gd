class_name Bindings
extends RefCounted
## Map physical user preferences back to the default command keys.
const FILE := "user://teclas.cfg"
const KEYS := [KEY_W,KEY_A,KEY_S,KEY_D,KEY_SHIFT,KEY_SPACE,KEY_E,KEY_F,KEY_B,KEY_TAB,KEY_M,KEY_I,KEY_P,KEY_K,KEY_T,KEY_V,KEY_R,KEY_Q,KEY_ESCAPE,KEY_1,KEY_2,KEY_3,KEY_4,KEY_F2,KEY_F3,KEY_F5]
var mapped := {}
var commands := {}

func _init() -> void:
	var cfg := ConfigFile.new()
	var make := cfg.load(FILE)!=OK
	for key: Key in KEYS:
		var name := OS.get_keycode_string(key)
		if not cfg.has_section_key("teclas",name):
			cfg.set_value("teclas",name,name)
			make = true
		var value := OS.find_keycode_from_string(cfg.get_value("teclas",name,name))
		if value==KEY_NONE or commands.has(value):
			mapped.clear()
			commands.clear()
			push_warning("Tecla repetida ou inválida. Usando atalhos padrão.")
			return
		mapped[key] = value
		commands[value] = key
	if make: cfg.save(FILE)

func held(key: Key) -> bool:
	return Input.is_key_pressed(mapped.get(key,key))

func command(key: Key) -> Key:
	if commands.is_empty(): return key
	return commands.get(key,KEY_NONE)
