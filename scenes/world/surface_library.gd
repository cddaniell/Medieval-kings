extends RefCounted

static func pigment(mat: ShaderMaterial, enabled: bool) -> void:
	mat.set_shader_parameter("relief",enabled)
	if enabled and not mat.get_shader_parameter("layer0Diffuse"):
		mat.set_shader_parameter("layer0Diffuse",load("res://assets/pbr/medieval_wood_Diffuse.jpg"))
		mat.set_shader_parameter("layer0arm",load("res://assets/pbr/medieval_wood_arm.jpg"))
		mat.set_shader_parameter("layer0nor_gl",load("res://assets/pbr/medieval_wood_nor_gl.jpg"))
		mat.set_shader_parameter("layer1Diffuse",load("res://assets/pbr/old_stone_wall_Diffuse.jpg"))
		mat.set_shader_parameter("layer1arm",load("res://assets/pbr/old_stone_wall_arm.jpg"))
		mat.set_shader_parameter("layer1nor_gl",load("res://assets/pbr/old_stone_wall_nor_gl.jpg"))
		mat.set_shader_parameter("layer2Diffuse",load("res://assets/pbr/thatch_roof_angled_Diffuse.jpg"))
		mat.set_shader_parameter("layer2arm",load("res://assets/pbr/thatch_roof_angled_arm.jpg"))
		mat.set_shader_parameter("layer2nor_gl",load("res://assets/pbr/thatch_roof_angled_nor_gl.jpg"))

static func soil(mat: ShaderMaterial, enabled: bool) -> void:
	mat.set_shader_parameter("relief",enabled)
	if enabled and not mat.get_shader_parameter("layer0Diffuse"):
		mat.set_shader_parameter("layer0Diffuse",load("res://assets/pbr/stony_dirt_path_Diffuse.jpg"))
		mat.set_shader_parameter("layer0arm",load("res://assets/pbr/stony_dirt_path_arm.jpg"))
		mat.set_shader_parameter("layer0nor_gl",load("res://assets/pbr/stony_dirt_path_nor_gl.jpg"))
		mat.set_shader_parameter("layer1Diffuse",load("res://assets/pbr/grass_ground_Diffuse.jpg"))
		mat.set_shader_parameter("layer1arm",load("res://assets/pbr/grass_ground_arm.jpg"))
		mat.set_shader_parameter("layer1nor_gl",load("res://assets/pbr/grass_ground_nor_gl.jpg"))
