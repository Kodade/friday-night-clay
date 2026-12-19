extends RefCounted

const Oval = preload("res://scripts/oval.gd")
const NUMBER := 37

var pos := Vector2(0, -Oval.RADIUS)
var heading := 0.0
var travel := 0.0
var speed := 0.0
var yaw_rate := 0.0
var slip := 0.0
var steering := 0.0
var load_front := 0.0
var rpm := 1100.0
var spin_direction := 0.0
var spinning: bool:
	get:
		return spin_direction != 0

var contacts := 0


func step(dt: float, steer: float, throttle: float, brake: float, analog := false) -> void:
	steering = move_toward(steering, steer, dt * (7.5 if analog else 3.4))
	var accel := throttle * 10.5 - brake * 17.0 - 1.2 - speed * speed * 0.006
	accel -= speed * minf(absf(slip), 1.5) * 0.48
	load_front = lerpf(load_front, clampf(-accel / 14.0, -1, 1), 5 * dt)
	speed = maxf(0, speed + accel * dt)

	# The chassis can rotate faster than the tires can bend the velocity vector.
	# Lifting frees rear grip. Braking loads the front and sharpens turn-in.
	var demand := steering * minf(speed * 0.19, 1.48)
	demand *= 0.85 + throttle * 0.36 + load_front * 0.32
	# A spin keeps its direction when signed slip wraps through the half turn.
	if speed < 3 or (speed < 8 and absf(slip) < .25):
		spin_direction = 0
	elif not spinning and absf(slip) > 0.93:
		spin_direction = signf(slip)
	if spinning:
		demand = spin_direction * 3.6
		speed = maxf(0, speed - 9 * dt)
	yaw_rate = lerpf(yaw_rate, demand, dt * 8)
	heading += yaw_rate * dt
	var grip := (24.0 - throttle * throttle * 9.0) / maxf(speed, 1)
	travel += clampf(angle_difference(travel, heading) * (6.5 - 4 * throttle), -grip, grip) * dt
	if speed < 3:
		spin_direction = 0
		travel = lerp_angle(travel, heading, 12 * dt)
		yaw_rate *= speed / 3
	slip = angle_difference(travel, heading)
	pos += Vector2.from_angle(travel) * speed * dt
	_resolve_edges()
	rpm = clampf(1100 + speed * 167 + throttle * (420 + absf(slip) * 1900), 1100, 8500)


func _resolve_edges() -> void:
	var radial := Oval.radial(pos)
	var lane := radial.length() - Oval.RADIUS
	# Support radius of the rotated body, including the nose in a spin.
	var normal := radial.normalized()
	var forward := Vector2.from_angle(heading)
	var margin := absf(normal.dot(forward)) * 2.35 + absf(normal.cross(forward)) * 1.16
	var limit := Oval.WIDTH / 2 - margin
	if absf(lane) <= limit:
		return
	contacts += 1
	normal *= signf(lane)
	pos -= normal * (absf(lane) - limit)
	var velocity := Vector2.from_angle(travel) * speed
	if velocity.dot(normal) > 0:
		velocity = velocity.slide(normal) - normal * speed * 0.08
		speed = velocity.length() * 0.96
		travel += angle_difference(travel, velocity.angle())
		slip = angle_difference(travel, heading)
