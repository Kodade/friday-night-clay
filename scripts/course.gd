extends "res://scripts/shapes.gd"

const Oval = preload("res://scripts/oval.gd")
const STEEL := Color("52627b")
const LAMP := Color("fff6da")
var glow := GradientTexture2D.new()
var mat := ShaderMaterial.new()
var rng := RandomNumberGenerator.new()


func _ready() -> void:
	rng.seed = 37
	glow.fill = GradientTexture2D.FILL_RADIAL
	glow.fill_from = Vector2(.5, .5)
	glow.fill_to = Vector2(1, .5)
	glow.gradient = Gradient.new()
	glow.gradient.colors = PackedColorArray([Color(1, .93, .75, .66), Color(.52, .69, 1, 0)])
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(300, 300)
	mat.shader = preload("res://scripts/clay.gdshader")
	mat.set_shader_parameter("half_straight", Oval.HALF)
	mat.set_shader_parameter("radius", Oval.RADIUS)
	plane.material = mat
	ground.mesh = plane
	add_child(ground)
	for i in 160:
		var s := Oval.LENGTH * i / 160
		var a := Oval.world(Oval.point(s, 9.2))
		var b := Oval.world(Oval.point(s + Oval.LENGTH / 160, 9.2))
		var mid := (a + b) / 2
		var yaw := atan2(a.z - b.z, b.x - a.x)
		var span := a.distance_to(b) + 0.04
		var paint := Color("d6c4aa").darkened(rng.randf_range(0, 0.22))
		box(mid + Vector3.UP * 0.58, Vector3(span, 1.16, 0.4), paint, yaw)
		box(mid + Vector3.UP * 0.17, Vector3(span, 0.34, 0.42), Color("915235"), yaw)
		box(
			mid + Vector3.UP * 1.1,
			Vector3(span, 0.12, 0.42),
			Color("bf4326") if i % 8 < 4 else LAMP,
			yaw
		)
		box(a + Vector3.UP * 2.5, Vector3(.08, 5, .08), STEEL)
		for j in 6:
			box(mid + Vector3.UP * (1.6 + j * .66), Vector3(span, .025, .025), STEEL, yaw)
		if i % 4 == 0:
			var tire := Oval.world(Oval.point(s, -9.65), .19)
			drum(tire, Vector3(1.26, .38, 1.26), Color("dacbb4"))
			drum(tire + Vector3.UP * .18, Vector3(.74, .04, .74), Color("362a28"))
		if i % 10 == 0:
			_pole(Oval.world(Oval.point(s, 11)), yaw)
		for j in 3:
			var tree := Oval.world(Oval.point(s, rng.randf_range(33, 52)))
			var h := rng.randf_range(3, 8)
			var leaves := Color("11263b").darkened(rng.randf_range(0, .45))
			drum(tree + Vector3.UP * h * .5, Vector3(5, h, 5), leaves)
			drum(tree + Vector3.UP * h, Vector3(3.4, 2, 3.4), leaves)
	_stands()
	# Turn one water tower and turn three striped silos.
	drum(Vector3(97, 7, 12), Vector3(4, 14, 4), STEEL)
	drum(Vector3(97, 15, 12), Vector3(11, 6, 11), Color("287aca"))
	drum(Vector3(97, 18, 12), Vector3(11.4, .5, 11.4), LAMP)
	lettering("PALMETTO", Vector3(92, 15, 15), 1.15, -1.05)
	for x in [-99, -108]:
		drum(Vector3(x, 7, 0), Vector3(8, 14, 8), Color("d44820"))
		for y in [9, 12]:
			drum(Vector3(x, y, 0), Vector3(8.1, 1.6, 8.1), LAMP)
	finish()


func _pole(p: Vector3, yaw: float) -> void:
	box(p + Vector3.UP * 6, Vector3(.18, 12, .18), STEEL)
	box(p + Vector3.UP * 12, Vector3(4, 1.8, .22), STEEL, yaw)
	var halo := Sprite3D.new()
	halo.texture = glow
	halo.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	halo.position = p + Vector3.UP * 12 + Vector3(0, 0, -.55).rotated(Vector3.UP, yaw)
	halo.pixel_size = .116
	add_child(halo)
	for j in 10:
		var offset := Vector3((j % 5 - 2) * .76, 11.62 + floor(j / 5.0) * .76, -.2)
		box(p + offset.rotated(Vector3.UP, yaw), Vector3(.58, .58, .36), LAMP, yaw)


func _stands() -> void:
	for j in 9:
		var y := 1.6 + j * .65
		var z := 51.0 + j
		box(Vector3(0, y, z), Vector3(72, .4, 1), Color("423538"))
		for i in 104:
			if rng.randf() < .23:
				continue
			var x := i * .68 - 35
			var shirt := Color.from_hsv(rng.randf(), .45, rng.randf_range(.27, .78))
			box(Vector3(x, y + .58, z), Vector3(.46, .8, .39), shirt)
			drum(Vector3(x, y + 1.1, z), Vector3(.31, .33, .31), Color("d59469"))
	box(Vector3(0, 9, 60), Vector3(16, 4, 5), Color("422f31"))
	box(Vector3(0, 10, 57.4), Vector3(15, 1.4, .2), Color("ffcd7c"))
	box(Vector3(0, 11.3, 60), Vector3(17, .5, 6), STEEL)
	lettering("PALMETTO SPEEDWAY", Vector3(0, 8, 57.3), 1.15, PI)


func shade_car(pos: Vector2, heading: float) -> void:
	mat.set_shader_parameter("car", Vector2(pos.x, -pos.y))
	mat.set_shader_parameter("forward_axis", Vector2(cos(heading), -sin(heading)))
