extends RefCounted

const Oval = preload("res://scripts/oval.gd")
const MAX_SAMPLES := 18002  # Five minutes at 60 Hz plus both boundaries.
var laps := 0
var last := 0.0
var elapsed := 0.0
var invalid := false
var best: Array = []
var recording: Array = []
var previous := Vector4(0, -Oval.RADIUS, 0, 0)


func reset() -> void:
	previous = Vector4(0, -Oval.RADIUS, 0, 0)
	_discard(false)


func _discard(failed: bool) -> void:
	recording = []
	elapsed = 0
	invalid = failed


# Half-open quadrants put exact gate hits in the new sector, including x=0 at finish.
static func sector(p: Vector2) -> int:
	if p.x >= 0 and p.y < 0:
		return 0
	if p.x > 0 and p.y >= 0:
		return 1
	return 2 if p.y > 0 else 3


static func on_track(p: Vector2) -> bool:
	return absf(Oval.radial(p).length() - Oval.RADIUS) <= Oval.WIDTH / 2


# At 60 Hz even top speed is under 0.7 m/tick. Leave room for edge correction.
static func legal_step(a: Vector2, b: Vector2) -> bool:
	return on_track(b) and a.distance_to(b) <= 1.0 and (sector(b) - sector(a) + 4) % 4 <= 1


static func interpolate(a: Vector4, b: Vector4, weight: float) -> Vector4:
	var pose := a.lerp(b, weight)
	pose.z = lerp_angle(a.z, b.z, weight)
	return pose


func _sample(pose: Vector4) -> void:
	var sample := [elapsed, pose]
	sample.make_read_only()
	recording.append(sample)


# Returns true only for a new best. Split the crossing tick between adjacent laps.
func advance(dt: float, pose: Vector4) -> bool:
	var start := previous
	previous = pose
	var a := Vector2(start.x, start.y)
	var b := Vector2(pose.x, pose.y)
	if not on_track(a) or not legal_step(a, b) or recording.size() >= MAX_SAMPLES:
		_discard(true)
		return false
	var improved := false
	if sector(a) == 3 and sector(b) == 0:
		var fraction := -a.x / (b.x - a.x)
		var line := interpolate(start, pose, fraction)
		line.x = 0
		if not recording.is_empty():
			elapsed += dt * fraction
			_sample(line)
			laps += 1
			last = elapsed
			if best.is_empty() or last < duration():
				recording.make_read_only()
				best = recording
				improved = true
		_discard(false)
		_sample(line)
		dt *= 1.0 - fraction
	elif recording.is_empty():
		if invalid or a.x != 0 or b.x <= 0:
			return false
		_sample(start)
	if dt > 0:
		elapsed += dt
		_sample(pose)
	return improved


func duration() -> float:
	return 0.0 if best.is_empty() else best.back()[0]


func playing() -> bool:
	return not recording.is_empty() and not best.is_empty() and elapsed <= duration()


func replay() -> Vector4:
	var low := 0
	var high := best.size() - 1
	while high - low > 1:
		var mid := (low + high) >> 1
		if best[mid][0] <= elapsed:
			low = mid
		else:
			high = mid
	var weight := inverse_lerp(best[low][0], best[high][0], elapsed)
	return interpolate(best[low][1], best[high][1], weight)
