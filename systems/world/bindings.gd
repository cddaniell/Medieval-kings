class_name Bindings
extends RefCounted
## Map physical user preferences back to the default command keys.
const FILE := "user://teclas.cfg"
const KEYS := [KEY_W,KEY_A,KEY_S,KEY_D,KEY_SHIFT,KEY_SPACE,KEY_E,KEY_F,KEY_B,KEY_TAB,KEY_M,KEY_I,KEY_P,KEY_K,KEY_T,KEY_V,KEY_R,KEY_Q,KEY_ESCAPE,KEY_1,KEY_2,KEY_3,KEY_4,KEY_F2,KEY_F3,KEY_F5,KEY_G]
var mapped := {}
var commands := {}

func _init() -> void:
	var cfg := ConfigFile.new()
	var make := cfg.load(FILE)!=OK
	for key: Key in KEYS:
		var name := OS.get_keycode_string(key)
		if not cfg.has_section_key("teclas",name):
			var fallback := name
			# Preserve an older layout where G was already reassigned.
			if key==KEY_G and commands.has(KEY_G):
				for candidate in [KEY_G,KEY_H,KEY_J,KEY_L]:
					if not commands.has(candidate):
						fallback = OS.get_keycode_string(candidate)
						break
			cfg.set_value("teclas",name,fallback)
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

const LABELS := ["Avançar","Esquerda","Recuar","Direita","Correr","Saltar","Interagir","Inspecionar","Construir","Vista aérea","Mapa","Estoque","Moradores","Reino","Comércio","Câmera","Rotação","Voltar","Pausa","Tempo 1×","Tempo 2×","Tempo 5×","Tempo 10×","Ocultar HUD","Diagnóstico","Salvar","Duelo de treino"]
func label(key: Key) -> String:
	return OS.get_keycode_string(mapped.get(key,key))

func remap(key: Key,value: Key) -> String:
	if key not in KEYS or value==KEY_NONE or OS.find_keycode_from_string(OS.get_keycode_string(value))!=value: return "Tecla inválida."
	var next := mapped.duplicate()
	for other: Key in KEYS:
		var assigned: Key = mapped.get(other,other)
		if other!=key and assigned==value: return "Tecla já atribuída a "+LABELS[KEYS.find(other)]+"."
		next[other] = assigned
	next[key] = value
	return store_keys(next)

func store_keys(next: Dictionary) -> String:
	var cfg := ConfigFile.new()
	var reverse := {}
	for key: Key in KEYS:
		var value: Key = next.get(key,key)
		next[key] = value
		reverse[value] = key
		cfg.set_value("teclas",OS.get_keycode_string(key),OS.get_keycode_string(value))
	if cfg.save(FILE)!=OK: return "Não foi possível gravar as teclas."
	commands = reverse
	mapped = next
	return "Teclas atualizadas."
