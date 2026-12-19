extends Node3D

const Drive = preload("res://scripts/drive.gd")
const Oval = preload("res://scripts/oval.gd")
const Timing = preload("res://scripts/timing.gd")
const Record = preload("res://scripts/record.gd")
var timing := Timing.new()
var record_path := "" if DisplayServer.get_name() == "headless" else "user://palmetto.pb"
var car := Drive.new()
var paused := false
var focused := true
var chase := 0.0
var ghost_tint := StandardMaterial3D.new()


func _ready() -> void:
	if not record_path.is_empty() and FileAccess.file_exists(record_path):
		timing.best = Record.read(record_path)
	_prepare_ghost()
	_present(0)


func _prepare_ghost() -> void:
	ghost_tint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ghost_tint.albedo_color = Color("a7c6ff66")
	ghost_tint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	for mesh in $Ghost.find_children("*", "MultiMeshInstance3D", true, false):
		mesh.material_override = ghost_tint
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for label in $Ghost.find_children("*", "Label3D", true, false):
		label.hide()


func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_WINDOW_FOCUS_OUT]:
		focused = false
		paused = true
		if is_node_ready():
			_present(0)
	elif what in [NOTIFICATION_APPLICATION_FOCUS_IN, NOTIFICATION_WM_WINDOW_FOCUS_IN]:
		focused = true


func _input(event: InputEvent) -> void:
	if not focused or not event.is_pressed() or event.is_echo():
		return
	if event is InputEventKey:
		if event.keycode in [KEY_ESCAPE, KEY_P]:
			paused = not paused
		elif event.keycode == KEY_R:
			reset()
	elif event is InputEventJoypadButton:
		var pads := Input.get_connected_joypads()
		if pads.is_empty() or event.device != pads[0]:
			return
		if event.button_index == JOY_BUTTON_START:
			paused = not paused
		elif event.button_index == JOY_BUTTON_Y:
			reset()
	_present(0)


func reset() -> void:
	car = Drive.new()
	timing.reset()
	chase = car.heading
	_present(0)


func _physics_process(dt: float) -> void:
	if paused:
		return
	var left := Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)
	var right := Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)
	var gas := Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)
	var brake := Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN)
	var pad := Input.get_connected_joypads()
	var steer := float(left) - float(right)
	var throttle := float(gas)
	var braking := float(brake)
	var analog := not pad.is_empty() and not (left or right)
	if not pad.is_empty():
		if analog:
			steer = stick(-Input.get_joy_axis(pad[0], JOY_AXIS_LEFT_X))
		throttle = maxf(throttle, Input.get_joy_axis(pad[0], JOY_AXIS_TRIGGER_RIGHT))
		braking = maxf(braking, Input.get_joy_axis(pad[0], JOY_AXIS_TRIGGER_LEFT))
	drive(dt, steer, throttle, braking, analog)


func drive(dt: float, steer: float, throttle: float, braking: float, analog: bool) -> void:
	if paused:
		return
	car.step(dt, steer, throttle, braking, analog)
	var pose := Vector4(car.pos.x, car.pos.y, car.heading, car.steering)
	if timing.advance(dt, pose) and not record_path.is_empty():
		if not Record.save(record_path, timing.best):
			push_warning("Personal best kept in memory. Check " + record_path)
	_present(dt)


static func stick(axis: float) -> float:
	var amount := maxf(0, (absf(axis) - .12) / .88)
	return signf(axis) * pow(amount, 1.35)


func _present(dt: float) -> void:
	$Ghost.visible = timing.playing()
	if $Ghost.visible:
		var pose := timing.replay()
		var ghost_pos := Vector2(pose.x, pose.y)
		# Fade coplanar panels so the replay cannot mottle the player's paint.
		ghost_tint.albedo_color.a = .4 * smoothstep(0, 1.5, car.pos.distance_to(ghost_pos))
		$Ghost.position = Oval.world(ghost_pos)
		$Ghost.rotation.y = pose.z - PI / 2
		for wheel in $Ghost.fronts:
			wheel.rotation.y = pose.w * .43
	$Modified.position = Oval.world(car.pos)
	$Modified.rotation.y = car.heading - PI / 2
	for wheel in $Modified.fronts:
		wheel.rotation.y = car.steering * .43
	var aim := car.travel + clampf(car.slip, -.7, .7) * .33
	if car.speed < 3:
		aim = car.heading
	chase = lerp_angle(chase, aim, 1 - exp(-10 * dt))
	var camera := $Camera3D
	var direction := Vector2.from_angle(chase)
	var eye := car.pos - direction * 6.2
	var radial := Oval.radial(eye)
	# Keep the fence out of the sight line, even when backing toward it.
	eye -= radial.normalized() * maxf(0, radial.length() - Oval.RADIUS - 8.5)
	# Pull the target back before the camera finishes rising to keep the tail in frame.
	var lost := 6.2 - eye.distance_to(car.pos)
	var look_ahead := lerpf(3.8, 0, smoothstep(0, 1.15, lost))
	camera.position = Oval.world(eye, 3.05 + 4.2 * smoothstep(0, 3, lost))
	var lead := clampf(car.yaw_rate * .32, -.24, .24) * smoothstep(3, 12, car.speed)
	camera.look_at(Oval.world(car.pos + direction.rotated(lead) * look_ahead, .45))
	$Course.shade_car(car.pos, car.heading)
	$Overlay/HUD.update_state(car, paused, timing)
