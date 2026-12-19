extends RefCounted

const Timing = preload("res://scripts/timing.gd")
const VERSION := 1
const HEADER_BYTES := 20
const SAMPLE_BYTES := 24
const WAIT_MS := 40
const STALE_SECONDS := 60
const TICK := 1.0 / 60


static func read(path: String) -> Array:
	var file := FileAccess.open(path, FileAccess.READ)
	if not file or file.get_length() < HEADER_BYTES:
		return []
	if file.get_buffer(4).get_string_from_ascii() != "FNCP" or file.get_32() != VERSION:
		return []
	var count := file.get_32()
	var seconds := file.get_double()
	if count < 2 or count > Timing.MAX_SAMPLES:
		return []
	if file.get_length() != HEADER_BYTES + SAMPLE_BYTES * count:
		return []
	var result := []
	var previous := Vector2.ZERO
	var time := 0.0
	for i in count:
		var stamp := file.get_double()
		var pose := Vector4(file.get_float(), file.get_float(), file.get_float(), file.get_float())
		var pos := Vector2(pose.x, pose.y)
		if not is_finite(stamp) or not pose.is_finite() or absf(pose.w) > 1:
			return []
		if i == 0:
			if stamp != 0 or pos.x != 0 or pos.y >= 0 or not Timing.on_track(pos):
				return []
		else:
			var dt := stamp - time
			if dt <= 0 or dt > TICK + 1e-8 or not Timing.legal_step(previous, pos):
				return []
			if i > 1 and i < count - 1 and absf(dt - TICK) > 1e-8:
				return []
			var prior: Vector4 = result.back()[1]
			if absf(pose.z - prior.z) > .07 or absf(pose.w - prior.w) > .13:
				return []
			var finish := Timing.sector(previous) == 3 and Timing.sector(pos) == 0
			if finish != (i == count - 1):
				return []
		time = stamp
		previous = pos
		var sample := [time, pose]
		sample.make_read_only()
		result.append(sample)
	if previous.x != 0 or seconds != time:
		return []
	result.make_read_only()
	return result


static func save(path: String, best: Array) -> bool:
	if best.is_empty():
		return false
	# Publish the verified candidate and its unique ownership token together.
	var nonce := Crypto.new().generate_random_bytes(16).hex_encode()
	var token := "%d-%s.tmp" % [int(Time.get_unix_time_from_system()), nonce]
	var stage := path + "." + token
	if DirAccess.make_dir_absolute(stage) != OK:
		return false
	var temp := stage.path_join(token)
	var file := FileAccess.open(temp, FileAccess.WRITE)
	if not file:
		DirAccess.remove_absolute(stage)
		return false
	file.store_buffer("FNCP".to_ascii_buffer())
	file.store_32(VERSION)
	file.store_32(best.size())
	file.store_double(best.back()[0])
	for sample in best:
		var pose: Vector4 = sample[1]
		file.store_double(sample[0])
		file.store_float(pose.x)
		file.store_float(pose.y)
		file.store_float(pose.z)
		file.store_float(pose.w)
	file.close()
	var lock := path + ".lock"
	if read(temp) != best or not _acquire(stage, lock):
		DirAccess.remove_absolute(temp)
		DirAccess.remove_absolute(stage)
		return false

	var candidate := lock.path_join(token)
	var saved := _replace_if_faster(path, candidate, best.back()[0])
	if not saved:
		DirAccess.remove_absolute(candidate)
	DirAccess.remove_absolute(lock)  # Only succeeds if still empty.
	return saved


static func _acquire(stage: String, lock: String) -> bool:
	# A directory rename cannot replace another writer's nonempty directory.
	var deadline := Time.get_ticks_msec() + WAIT_MS
	while DirAccess.rename_absolute(stage, lock) != OK:
		if Time.get_ticks_msec() >= deadline:
			return false
		_recover(lock)
		OS.delay_msec(1)
	return true


static func _recover(lock: String) -> void:
	var dir := DirAccess.open(lock)
	if not dir:
		return
	for token in dir.get_files():
		var stamp := token.get_slice("-", 0)
		if not token.match("*.tmp") or not stamp.is_valid_int():
			return
		if Time.get_unix_time_from_system() - int(stamp) <= STALE_SECONDS:
			return
		# Revoke only this candidate. A suspended writer can no longer publish it.
		DirAccess.rename_absolute(lock.path_join(token), lock + "." + token)
	DirAccess.remove_absolute(lock)


static func _replace_if_faster(path: String, candidate: String, seconds: float) -> bool:
	if FileAccess.file_exists(path):
		var existing := read(path)
		# Keep unrecognized or damaged files intact for recovery.
		if existing.is_empty() or existing.back()[0] <= seconds:
			return false
	return DirAccess.rename_absolute(candidate, path) == OK
