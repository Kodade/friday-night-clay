extends RefCounted

const Timing = preload("res://scripts/timing.gd")
const VERSION := 1
const HEADER_BYTES := 20
const SAMPLE_BYTES := 24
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
	if FileAccess.file_exists(path):
		var existing := read(path)
		# Keep unrecognized or damaged files intact for recovery.
		if existing.is_empty() or existing.back()[0] <= best.back()[0]:
			return false
	# A previous interrupted write may still be recoverable.
	var temp := path + ".%d-%d.tmp" % [OS.get_process_id(), Time.get_ticks_usec()]
	var file := FileAccess.open(temp, FileAccess.WRITE)
	if not file:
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
	if read(temp) != best:
		DirAccess.remove_absolute(temp)
		return false
	if DirAccess.rename_absolute(temp, path) != OK:
		DirAccess.remove_absolute(temp)
		return false
	return true
