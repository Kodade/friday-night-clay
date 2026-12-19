extends SceneTree

const Timing = preload("res://scripts/timing.gd")
const Record = preload("res://scripts/record.gd")
const Oval = preload("res://scripts/oval.gd")
const Driver = preload("res://tests/handling.gd")
const Main = preload("res://scenes/main.tscn")
const DT := 1.0 / 60
var reference := preload("res://scripts/drive.gd").new()
var failed := false
var path := ""


func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failed = true


func _initialize() -> void:
	await process_frame
	path = OS.get_temp_dir().path_join("fnc-%d-%d.pb" % [OS.get_process_id(), Time.get_ticks_usec()])
	gates()
	var main := scene()
	check(main.timing.best.is_empty() and not main.get_node("Ghost").visible, "Dirty start")
	lap(main, 4, 17)
	var first: Array = main.timing.best
	check(first.is_read_only() and first[0].is_read_only(), "Mutable best")
	check(Record.read(path) == first, "First PB not saved")
	lap(main, -4, 18)
	var best: Array = main.timing.best
	check(main.timing.last < first.back()[0] and best != first, "No PB replacement")
	check(Record.read(path) == best, "Replacement not saved")
	check(not Record.save(path, first) and Record.read(path) == best, "Stale save won")
	# A truncated challenger must fail verification before replacing a valid record.
	var partial := best.slice(0, -1)
	check(not Record.save(path, partial) and Record.read(path) == best, "Partial write won")
	lap(main, 4, 17)
	check(main.timing.last > main.timing.duration() and main.timing.best == best, "Slower PB")
	check(main.car.contacts == 0 and main.timing.laps == 3, "Unexpected contacts or count")
	main.reset()
	check(main.timing.laps == 3 and not main.timing.playing() and main.timing.best == best, "Reset")
	main.free()
	main = scene()
	check(main.timing.best == best and main.timing.last == 0, "Restart lost PB")
	if main.timing.best == best and not best.is_empty():
		replay(main, best)
	main.free()
	storage(best)
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)
	quit(1 if failed else 0)


func scene() -> Node:
	var main := Main.instantiate()
	main.record_path = path
	root.add_child(main)
	main.set_physics_process(false)
	main.paused = false
	return main


func lap(main: Node, lane: float, speed: float) -> void:
	var count: int = main.timing.laps
	for tick in 2000:
		var input := Driver.controls(main.car, lane, speed)
		main.drive(DT, input.x, input.y, 0, true)
		reference.step(DT, input.x, input.y, 0, true)
		if main.car.pos != reference.pos or main.car.heading != reference.heading:
			check(false, "Replay changed driving")
			return
		if main.timing.laps > count:
			print("lap %d %.6f best %.6f samples %d" % [
				count + 1, main.timing.last, main.timing.duration(), main.timing.best.size()])
			return
	check(false, "No finish")


func replay(main: Node, best: Array) -> void:
	var ghost := main.get_node("Ghost")
	check(ghost.find_children("*", "CollisionObject3D", true, false).is_empty(), "Solid ghost")
	for i in 240:
		main.drive(DT, 0, .2, 0, true)
	var time: float = main.timing.elapsed
	var frozen: Transform3D = ghost.transform
	check(ghost.visible and absf(time - 4) < 1e-8, "Clock or ghost start")
	# A flying lap starts with a fractional sample interval.
	var a: Array = best[240]
	var b: Array = best[241]
	var pose: Vector4 = a[1].lerp(b[1], (time - a[0]) / (b[0] - a[0]))
	check(ghost.position.distance_to(Oval.world(Vector2(pose.x, pose.y))) < .001, "Replay drift")
	var key := InputEventKey.new()
	key.keycode = KEY_P
	key.pressed = true
	main._input(key)
	main._physics_process(DT)
	check(main.paused and time == main.timing.elapsed and frozen == ghost.transform, "Manual pause")
	main._input(key)
	main.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	main.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	main._physics_process(DT)
	check(main.paused and time == main.timing.elapsed and frozen == ghost.transform, "Pause drift")
	main._input(key)
	main.drive(DT, 0, 1, 0, true)
	check(main.timing.elapsed > time and ghost.transform != frozen, "Resume")
	main.car.pos = Vector2.ZERO
	main.drive(DT, 0, 0, 0, true)
	check(main.timing.invalid and not ghost.visible and main.timing.best == best, "Invalid ghost")
	main.reset()
	main.drive(DT, 0, 1, 0, true)
	check(ghost.visible and main.timing.elapsed == DT, "Restart ghost")
	for i in ceili(main.timing.duration() / DT):
		main.drive(DT, 0, 0, 1, true)
	check(not ghost.visible and not main.timing.invalid, "Ghost wrapped on slow lap")


func step(clock: Timing, p: Vector2) -> void:
	clock.advance(DT, Vector4(p.x, p.y, 0, 0))


func gates() -> void:
	var clock := Timing.new()
	for i in 60:
		step(clock, Oval.point(0))
	check(clock.elapsed == 0 and clock.laps == 0, "Stationary spawn")
	for i in 10:
		step(clock, Oval.point(.1))
		step(clock, Oval.point(-.1))
	check(clock.invalid and clock.laps == 0, "Reverse jitter")
	step(clock, Oval.point(0))
	check(not clock.invalid and clock.elapsed == 0, "Exact line restart")
	step(clock, Oval.point(Oval.LENGTH / 2))
	check(clock.invalid, "Skipped gates")
	clock.reset()
	for i in 20:
		step(clock, Vector2(.1, -38 + i * .5))
	check(clock.invalid, "Infield shortcut")
	clock.reset()
	for i in range(1, 202):
		step(clock, Oval.point(i * .5))
	step(clock, Oval.point(100.7))
	step(clock, Oval.point(100.4))
	check(clock.invalid and clock.laps == 0, "Reverse intermediate gate")
	for i in range(201, 805):
		step(clock, Oval.point(i * .5))
	step(clock, Oval.point(-.25))
	step(clock, Oval.point(.25))
	check(clock.laps == 0 and not clock.invalid, "Recovery awarded lap")
	for i in range(1, 805):
		step(clock, Oval.point(i * .5))
	step(clock, Oval.point(-.25))
	step(clock, Oval.point(.75))
	check(clock.laps == 1 and absf(clock.last / DT - 805.75) < 1e-6, "Split finish")
	check(absf(clock.elapsed / DT - .75) < 1e-6 and clock.best.back()[1].x == 0, "Remainder")
	clock.reset()
	for i in Timing.MAX_SAMPLES + 1:
		step(clock, Oval.point(.1))
	check(clock.invalid and clock.recording.is_empty(), "Unbounded lap")


func storage(best: Array) -> void:
	var valid := FileAccess.get_file_as_bytes(path)
	if valid.is_empty():
		check(false, "Missing record fixture")
		return
	var cases := [PackedByteArray(), valid.slice(0, -1), valid.slice(0, 20)]
	for version in [0, 2]:
		var old := valid.duplicate()
		old.encode_u32(4, version)
		cases.append(old)
	for offset in [12, 20, 44, 68]:
		var bad := valid.duplicate()
		bad.encode_double(offset, NAN)
		cases.append(bad)
	var duplicate := valid.duplicate()
	duplicate.encode_double(Record.HEADER_BYTES + Record.SAMPLE_BYTES, 0)
	cases.append(duplicate)
	var shortcut := valid.duplicate()
	shortcut.encode_float(Record.HEADER_BYTES + Record.SAMPLE_BYTES * 100 + 8, 999)
	cases.append(shortcut)
	for bad in cases:
		var file := FileAccess.open(path, FileAccess.WRITE)
		file.store_buffer(bad)
		file.close()
		check(Record.read(path).is_empty() and not Record.save(path, best), "Bad save accepted")
		check(FileAccess.get_file_as_bytes(path) == bad, "Damaged save overwritten")
