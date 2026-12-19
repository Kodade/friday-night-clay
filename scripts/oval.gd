extends RefCounted

# Metres in (east, north). Positive angles turn left. Godot north is -Z.
const LENGTH := 402.336
const RADIUS := 38.0
const HALF := (LENGTH - TAU * RADIUS) / 4.0
const WIDTH := 18.0


static func world(p: Vector2, height := 0.0) -> Vector3:
	return Vector3(p.x, height, -p.y)


static func radial(p: Vector2) -> Vector2:
	return p - Vector2(clampf(p.x, -HALF, HALF), 0)


# Starts halfway along the front straight. Offset is positive toward the wall.
static func point(distance: float, offset := 0.0) -> Vector2:
	var s := fposmod(distance + HALF, LENGTH)
	var sign_half := 1.0
	if s >= LENGTH / 2:
		s -= LENGTH / 2
		sign_half = -1.0
	var radius := RADIUS + offset
	if s < HALF * 2:
		return sign_half * Vector2(s - HALF, -radius)
	var angle := (s - HALF * 2) / RADIUS - PI / 2
	return sign_half * (Vector2(HALF, 0) + Vector2.from_angle(angle) * radius)
