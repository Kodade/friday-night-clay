extends SceneTree

const Oval = preload("res://scripts/oval.gd")
var failed := false


func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failed = true


func _initialize() -> void:
	var main := preload("res://scenes/main.tscn").instantiate()
	main.record_path = ""
	root.add_child(main)
	await process_frame
	check(Oval.point(0).is_equal_approx(Oval.point(Oval.LENGTH)), "Course is open")
	check(Oval.point(1).x > 0 and Oval.point(0).y < 0, "Expected CCW start")
	check(
		root.get_camera_3d() != null and main.get_node("Course").get_child_count() > 0,
		"Missing scene"
	)
	check(main.stick(.1) == 0 and is_equal_approx(main.stick(-1), -1.0), "Pad range")
	main.car.step(1.0 / 60, 1, 1, 0)
	var before: Vector2 = main.car.pos
	main.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	var key := InputEventKey.new()
	key.keycode = KEY_P
	key.pressed = true
	main._input(key)
	main.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	main._physics_process(1.0 / 60)
	check(main.paused and main.car.pos == before, "Focus restored without explicit resume")
	main._input(key)
	check(not main.paused, "Could not resume")
	var gas := InputEventKey.new()
	gas.keycode = KEY_W
	gas.pressed = true
	Input.parse_input_event(gas)
	Input.flush_buffered_events()
	var initial_speed: float = main.car.speed
	main._physics_process(1.0 / 60)
	check(main.car.speed > initial_speed, "Keyboard throttle")
	gas = gas.duplicate()
	gas.pressed = false
	Input.parse_input_event(gas)
	Input.flush_buffered_events()
	main.reset()
	for i in 150:
		main.car.step(1.0 / 60, 0, 1, 0)
	for i in 75:
		main.car.step(1.0 / 60, 1, 1, 0)
	check(main.car.spinning, "Reset fixture did not spin")
	main._present(1.0 / 60)
	key.keycode = KEY_R
	main._input(key)
	check(
		(
			main.car.pos == Oval.point(0)
			and main.car.speed == 0
			and main.car.rpm == 1100
			and main.car.slip == 0
			and main.car.heading == 0
			and main.car.steering == 0
			and not main.car.spinning
			and main.chase == 0
		),
		"Dirty reset"
	)
	check(main.get_node("Modified").position == Oval.world(Oval.point(0)), "Visual reset lag")
	check_wall_camera(main, 321, 180)
	check_wall_camera(main, 340, 110)
	var pad := InputEventJoypadButton.new()
	pad.device = 77
	pad.pressed = true
	pad.button_index = JOY_BUTTON_START
	main._input(pad)
	check(not main.paused, "Unconnected pad paused")
	pad.button_index = JOY_BUTTON_Y
	var stopped = main.car
	main._input(pad)
	check(main.car == stopped, "Unconnected pad reset")
	quit(1 if failed else 0)


func check_wall_camera(main: Node, gas_ticks: int, brake_ticks: int) -> void:
	main.reset()
	# Bound the body and the wider wheels separately, including steering travel.
	var chassis := AABB(Vector3(-1.05, .225, -2.32), Vector3(2.1, 1.62, 4.56))
	var wheels := AABB(Vector3(-1.36, -.01, -2.03), Vector3(2.72, .91, 3.93))
	var camera := root.get_camera_3d()
	var body: Node3D = main.get_node("Modified")
	var frame := root.get_visible_rect()
	var clear := true
	for i in gas_ticks + brake_ticks:
		main.car.step(1.0 / 60, 0, float(i < gas_ticks), float(i >= gas_ticks))
		main._present(1.0 / 60)
		var eye := Vector2(camera.position.x, -camera.position.z)
		clear = clear and Oval.radial(eye).length() <= Oval.RADIUS + 8.51
		for bounds in [chassis, wheels]:
			for index in 8:
				var corner := body.to_global(bounds.get_endpoint(index))
				if not frame.has_point(camera.unproject_position(corner)):
					check(false, "Car cropped at tick %d with %d ticks of gas" % [i + 1, gas_ticks])
					return
	var rear := camera.unproject_position(body.to_global(Vector3(0, .85, 2.18)))
	print("wall stop rear ", rear, " viewport ", frame, " camera ", camera.position)
	check(main.car.speed == 0 and main.car.contacts > 0, "Wall stop fixture")
	check(clear and frame.has_point(rear), "Chase lost car or crossed fence")
