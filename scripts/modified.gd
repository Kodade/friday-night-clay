extends "res://scripts/shapes.gd"

const Drive = preload("res://scripts/drive.gd")
const BLUE := Color("104cd0")
const ORANGE := Color("ff6322")
const INK := Color("101725")
const TIRE := Color("211f24")
const METAL := Color("77859e")
var fronts := []


func _ready() -> void:
	box(Vector3(0, .4, 0), Vector3(1.5, .35, 4.2), INK)
	box(Vector3(0, .78, .72), Vector3(1.94, .74, 2.88), BLUE)
	box(Vector3(0, .84, -1.43), Vector3(1.26, .46, 1.52), BLUE)
	box(Vector3(0, .48, -2.25), Vector3(2, .12, .14), METAL)
	box(Vector3(0, 1.78, .17), Vector3(1.73, .09, 1.65), BLUE)
	box(Vector3(0, 1.22, 2.13), Vector3(2.03, .18, .09), INK)
	box(Vector3(0, 1.32, 2.13), Vector3(2.04, .035, .1), ORANGE)
	box(Vector3(0, .48, 2.17), Vector3(1.95, .1, .08), ORANGE)
	box(Vector3(0, .36, 2.19), Vector3(2.1, .09, .1), METAL)
	box(Vector3(-.34, 1.37, .29), Vector3(.43, .43, .46), INK)
	drum(Vector3(-.34, 1.48, .28), Vector3(.45, .08, .47), ORANGE)
	for i in 9:
		drum(Vector3(-.88 + i * .22, 1.159, 1.94), Vector3(.036, .024, .036), METAL)
		box(Vector3(-.88 + i * .22, 1.24, 2.182), Vector3(.026, .026, .014), METAL)
	for side in [-1, 1]:
		box(Vector3(.815 * side, 1.44, .19), Vector3(.045, .7, .055), INK)
		box(Vector3(.815 * side, 1.44, .38), Vector3(.045, .7, .055), INK)
		box(Vector3(.93 * side, .81, 2.17), Vector3(.05, .63, .03), INK)
		box(Vector3(.985 * side, 1.08, .72), Vector3(.036, .06, 2.9), Color("fff4dc"))
		for z in [-.56, .89]:
			box(Vector3(.78 * side, 1.43, z), Vector3(.09, .72, .09), INK)
		box(Vector3(.34 * side, 1.43, .86), Vector3(.065, .95, .065), METAL, 0, side * .86)
		box(Vector3(.98 * side, .95, .72), Vector3(.035, .16, 2.9), ORANGE)
		box(Vector3(.78 * side, .48, -1.52), Vector3(.51, .09, .11), METAL)
		lettering(str(Drive.NUMBER), Vector3(1.01 * side, .8, .14), .61, side * PI / 2)
		_wheel(side, 1.44, false)
		_wheel(side, -1.53, true)
	var roof := lettering(str(Drive.NUMBER), Vector3(0, 1.836, .17), 1.02)
	roof.rotation.x = -PI / 2
	roof.outline_modulate = ORANGE
	roof.outline_size = 18
	lettering(str(Drive.NUMBER), Vector3(0, .85, 2.18), .46)
	var rng := RandomNumberGenerator.new()
	rng.seed = 37
	for i in 185:
		var y := .45 + pow(rng.randf(), 3) * .66
		var size := rng.randf_range(.012, .055)
		box(
			Vector3(rng.randf_range(-.96, .96), y, 2.165),
			Vector3(size, .7 * size, .013),
			Color("994f29")
		)
	finish()


func _wheel(side: int, z: float, front: bool) -> void:
	var wheel := preload("res://scripts/shapes.gd").new()
	add_child(wheel)
	wheel.position = Vector3(side * .99, .44, z)
	wheel.drum(Vector3.ZERO, Vector3(.88, .39, .88), TIRE, true)
	for i in 3:
		wheel.drum(Vector3((i - 1) * .1, 0, 0), Vector3(.894, .07, .894), Color("322928"), true)
	wheel.drum(Vector3.ZERO, Vector3(.54, .4, .54), METAL, true)
	wheel.drum(Vector3.ZERO, Vector3(.41, .41, .41), INK, true)
	wheel.drum(Vector3.ZERO, Vector3(.17, .43, .17), ORANGE, true)
	wheel.finish()
	if front:
		fronts.append(wheel)
