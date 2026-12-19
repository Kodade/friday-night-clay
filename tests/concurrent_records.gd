extends SceneTree

const Record = preload("res://scripts/record.gd")
const Oval = preload("res://scripts/oval.gd")
const ROUNDS := 30


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var fast := args[1] == "fast"
	var best := lap(21.133)
	var challenger := best if fast else lap(26.021)
	var previous := lap(30.5)
	if not fast and not Record.save(args[0].path_join("slow.pb"), challenger):
		return fail("invalid challenger", 0)
	for i in ROUNDS:
		var path := args[0].path_join("%d.pb" % i)
		if fast and i % 2 and not Record.save(path, previous):
			return fail("seed", i)
		if not barrier(path + ".ready", fast):
			return fail("start timeout", i)
		var saved := Record.save(path, challenger)
		if not barrier(path + ".done", fast):
			return fail("finish timeout", i)
		if fast and (not saved or Record.read(path) != best):
			return fail("lost fastest replay", i)
	if fast:
		if not failures(args[0].path_join("failure.pb"), previous, best):
			return fail("lock recovery", ROUNDS)
		if not DirAccess.get_directories_at(args[0]).is_empty():
			return fail("leaked lock or staging directory", ROUNDS)
		print("concurrent records: 15 empty, 15 seeded, timeout and recovery ok")
	quit()


func fail(reason: String, round_index: int) -> void:
	push_error("%s in round %d" % [reason, round_index])
	quit(1)


func barrier(path: String, fast: bool) -> bool:
	FileAccess.open(path + str(fast), FileAccess.WRITE).close()
	var deadline := Time.get_ticks_msec() + 5000
	while not FileAccess.file_exists(path + str(not fast)):
		if Time.get_ticks_msec() >= deadline:
			return false
		OS.delay_usec(100)
	return true


func lap(seconds: float) -> Array:
	var samples := []
	for i in range(ceili(seconds * 60) + 1):
		var t := minf(i / 60.0, seconds)
		var pos := Oval.point(Oval.LENGTH * t / seconds)
		if t == 0 or t == seconds:
			pos.x = 0
		samples.append([t, Vector4(pos.x, pos.y, 0, 0)])
	return samples


func failures(path: String, previous: Array, best: Array) -> bool:
	if not Record.save(path, previous):
		return false
	var lock := path + ".lock"
	DirAccess.make_dir_absolute(lock)
	var live := lock.path_join("%d-owner.tmp" % int(Time.get_unix_time_from_system()))
	FileAccess.open(live, FileAccess.WRITE).close()
	var start := Time.get_ticks_msec()
	if Record.save(path, best) or Time.get_ticks_msec() - start > 1000:
		return false
	if Record.read(path) != previous or not FileAccess.file_exists(live):
		return false
	var stale := "1-owner.tmp"
	DirAccess.rename_absolute(live, lock.path_join(stale))
	return Record.save(path, best) and Record.read(path) == best \
		and FileAccess.file_exists(lock + "." + stale) and not DirAccess.dir_exists_absolute(lock)
