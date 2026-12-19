extends Node3D

# Illustrative centerline only. M1 supplies the drivable surface and scale.
func point_at(fraction: float) -> Vector3:
	var angle := fraction * TAU
	return Vector3(7.0 * cos(angle), 0.0, 4.0 * sin(angle))


func _ready() -> void:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = Color("ea884f")
	var strip := BoxMesh.new()
	strip.size = Vector3(0.72, 0.10, 0.38)
	strip.material = material
	for i in range(96):
		var marker := MeshInstance3D.new()
		marker.mesh = strip
		add_child(marker)
		marker.position = point_at(i / 96.0)
		marker.look_at(point_at((i + 1) / 96.0))
