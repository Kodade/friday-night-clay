extends Control

const Drive = preload("res://scripts/drive.gd")
const Timing = preload("res://scripts/timing.gd")
const NIGHT := Color("081329")
const CREAM := Color("fff4dc")
const DUST := Color("b5c1d8")
const CLAY := Color("ff762e")
var timing: Timing
var car: Drive
var paused := false


func update_state(state: Drive, stopped: bool, clock: Timing) -> void:
	timing = clock
	car = state
	paused = stopped
	queue_redraw()


func line_at(value: String, x: float, y: float, pixels: int, color := CREAM) -> void:
	draw_string(
		ThemeDB.fallback_font, Vector2(x, y), value, HORIZONTAL_ALIGNMENT_LEFT, -1, pixels, color
	)


func _draw() -> void:
	if not car:
		return
	draw_set_transform(Vector2(28, 28))
	draw_colored_polygon([Vector2.ZERO, Vector2(342, 0), Vector2(326, 56), Vector2(0, 56)], NIGHT)
	draw_colored_polygon(
		[Vector2.ZERO, Vector2(76, 0), Vector2(60, 56), Vector2(0, 56)], Color("1857cf")
	)
	line_at(str(Drive.NUMBER), 10, 43, 40)
	line_at("PALMETTO SPEEDWAY", 86, 37, 21)
	draw_rect(Rect2(0, 56, 246, 34), NIGHT)
	line_at("SOLO  /  HOT LAPS", 10, 79, 14, DUST)
	line_at("LAP  %02d" % timing.laps, 148, 79, 16, CLAY)
	_timing_plate()
	draw_set_transform(size - Vector2(282, 144))
	draw_colored_polygon(
		[Vector2(28, 0), Vector2(254, 0), Vector2(254, 116), Vector2(0, 116)], NIGHT
	)
	line_at("%3d" % roundi(car.speed * 2.23694), 26, 73, 60)
	line_at("MPH", 143, 73, 15, DUST)
	line_at("%4d" % roundi(car.rpm), 178, 38, 24)
	line_at("RPM", 200, 62, 15, DUST)
	for i in 20:
		var x := 18 + i * 11
		var color := Color("a7c6ff") if i < 16 else CLAY
		draw_colored_polygon(
			[Vector2(x + 4, 86), Vector2(x + 12, 86), Vector2(x + 8, 102), Vector2(x, 102)],
			color if car.rpm >= (i + 1) * 425 else Color("395072")
		)
	if paused:
		draw_set_transform(size / 2)
		draw_rect(Rect2(-230, -58, 460, 116), NIGHT)
		line_at("PAUSED", -66, -4, 34)
		line_at("Esc  /  P  /  Start     Resume", -118, 32, 18, DUST)


func _timing_plate() -> void:
	draw_set_transform(Vector2(size.x - 292, 28))
	draw_colored_polygon(
		[Vector2(32, 0), Vector2(264, 0), Vector2(264, 144), Vector2(0, 144)], NIGHT
	)
	draw_colored_polygon(
		[Vector2(32, 0), Vector2(38, 0), Vector2(6, 144), Vector2(0, 144)], Color("1857cf")
	)
	var best := timing.duration()
	var current := "—" if timing.recording.is_empty() else "%.3f" % timing.elapsed
	if timing.invalid:
		_row("CURRENT", "INVALID", 32, Color("ff8577"))
	else:
		_row("CURRENT", current, 32, CLAY)
	_row("LAST", "%.3f" % timing.last if timing.last else "—", 64, CREAM)
	_row("BEST", "%.3f" % best if best else "—", 96, Color("86e5ba"))
	_row("VS BEST", "%+.3f" % (timing.last - best) if timing.last else "—", 128, CLAY)


func _row(title: String, value: String, y: int, tint: Color) -> void:
	line_at(title, 48, y - 2, 15, DUST)
	draw_string(
		ThemeDB.fallback_font, Vector2(132, y), value, HORIZONTAL_ALIGNMENT_RIGHT, 116, 24, tint
	)
