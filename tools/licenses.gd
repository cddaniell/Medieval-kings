extends SceneTree
func _init() -> void:
	var file := FileAccess.open("res://docs/ENGINE_LICENSES.txt",FileAccess.WRITE)
	file.store_line(Engine.get_license_text())
	for component in Engine.get_copyright_info():
		file.store_line(component.name)
		for part in component.parts:
			file.store_line(part.license)
			for line in part.copyright: file.store_line(line)
	var licenses := Engine.get_license_info()
	for key in licenses:
		file.store_line(key)
		file.store_line(licenses[key])
	quit()
