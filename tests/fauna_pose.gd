extends SceneTree
## Exporta as transformações executadas no Godot em coordenadas da espécie.
func _init() -> void:
	call_deferred("run")

func run() -> void:
	var fauna := preload("res://scenes/world/fauna.gd").new()
	root.add_child(fauna)
	var poses := []
	for i in 16:
		for t in 15: fauna.animate(1.0/30.0,Vector2.ZERO)
		var frame := {}
		var seen := {}
		for f in fauna.flock:
			if seen.has(f.species): continue
			seen[f.species] = true
			var model: Node3D = f.model
			if not f.wet and not f.flying:
				f.speed = 0.62 if i<8 else 0.0
				f.stride = i*TAU/8
				fauna.pose_animal(f,model,i*0.5)
			for piece: MeshInstance3D in model.find_children("*","MeshInstance3D",true,false):
				var tr := model.global_transform.affine_inverse()*piece.global_transform
				var matrix := []
				for j in 3: matrix.append([tr.basis.x[j],tr.basis.y[j],tr.basis.z[j],tr.origin[j]])
				frame[str(piece.name)] = matrix
		assert(seen.size()==13)
		poses.append(frame)
	var out := FileAccess.open(OS.get_cmdline_user_args()[0],FileAccess.WRITE)
	out.store_string(JSON.stringify(poses))
	out.close()
	print("OK • ",poses.size()," poses de ",poses[0].size()," partes")
	fauna.queue_free()
	await process_frame
	quit()
