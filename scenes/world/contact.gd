extends MultiMeshInstance3D
## Shared contact shade, including when the directional shadow atlas is disabled.
var count := 0

func _ready() -> void:
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var plane := PlaneMesh.new()
	plane.size = Vector2.ONE
	var brush := ShaderMaterial.new()
	brush.shader = preload("res://shaders/materials/contact.gdshader")
	material_override = brush
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = plane
	multimesh.instance_count = 96
	multimesh.visible_instance_count = 0

func mark(actor: Node3D, eye: Vector3, width: float, depth: float) -> void:
	if not actor.visible or count>=multimesh.instance_count: return
	var pos := actor.position
	if pos.distance_squared_to(eye)>44.0*44.0: return
	var p := Vector2(pos.x,pos.z)
	var normal := Vector3.UP
	var h := Land.height(p)
	if absf(pos.y-h)<0.15:
		var dx := Land.height(p+Vector2.RIGHT*0.25)-Land.height(p-Vector2.RIGHT*0.25)
		var dz := Land.height(p+Vector2.DOWN*0.25)-Land.height(p-Vector2.DOWN*0.25)
		normal = Vector3(-dx,0.5,-dz).normalized()
		pos.y = h
	pos.y += 0.023
	var basis3 := Basis(Quaternion(Vector3.UP,normal))*Basis(Vector3.UP,actor.rotation.y)
	var transform3 := Transform3D(basis3.scaled_local(Vector3(width,1,depth)),pos)
	multimesh.set_instance_transform(count,transform3)
	count += 1

func update(hero: Traveler, crowd: Array[Traveler], animals: Array, eye: Vector3) -> void:
	count = 0
	if not hero.jumping: mark(hero,eye,1.14,1.02)
	for resident in crowd: mark(resident,eye,1.06,0.92)
	for animal in animals:
		if animal.wet or animal.flying: continue
		match animal.species:
			"Hen","Cat","Hare": mark(animal.model,eye,0.78,0.49)
			"Courser","Cow","Buck": mark(animal.model,eye,2.76,1.17)
			_: mark(animal.model,eye,1.55,0.85)
	multimesh.visible_instance_count = count
