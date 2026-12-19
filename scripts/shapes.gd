extends Node3D

# Batch repeated scenery by primitive. Dimensions are in metres.
var boxes := []
var rounds := []


func box(p: Vector3, size: Vector3, color: Color, yaw := 0.0, roll := 0.0) -> void:
	var basis := Basis(Vector3.UP, yaw) * Basis(Vector3.BACK, roll)
	boxes.append([Transform3D(basis.scaled_local(size), p), color])


func drum(p: Vector3, size: Vector3, color: Color, axle := false) -> void:
	var basis := Basis(Vector3.BACK, PI / 2 if axle else 0.0)
	rounds.append([Transform3D(basis.scaled_local(size), p), color])


func finish() -> void:
	var cylinder := CylinderMesh.new()
	cylinder.height = 1.0
	cylinder.radial_segments = 20
	_batch(cylinder, rounds)
	_batch(BoxMesh.new(), boxes)
	boxes.clear()
	rounds.clear()


func _batch(mesh: PrimitiveMesh, parts: Array) -> void:
	if parts.is_empty():
		return
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 0.72
	mesh.material = mat
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.use_colors = true
	batch.mesh = mesh
	batch.instance_count = parts.size()
	for i in parts.size():
		batch.set_instance_transform(i, parts[i][0])
		batch.set_instance_color(i, parts[i][1])
	var node := MultiMeshInstance3D.new()
	node.multimesh = batch
	add_child(node)


func lettering(value: String, p: Vector3, height: float, yaw := 0.0) -> Label3D:
	var label := Label3D.new()
	label.text = value
	label.font_size = 96
	label.outline_size = 10
	label.outline_modulate = Color("081329")
	label.modulate = Color("fff4dc")
	label.pixel_size = height / 72
	label.position = p
	label.rotation.y = yaw
	add_child(label)
	return label
