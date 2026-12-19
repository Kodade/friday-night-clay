extends SceneTree

const Driver = preload("res://tests/handling.gd")


func _initialize() -> void:
	var main := preload("res://scenes/main.tscn").instantiate()
	main.record_path = ""
	root.add_child(main)
	await create_timer(.5).timeout
	main.set_physics_process(false)
	main.paused = false
	main.reset()
	for tick in 6000:
		main.paused = false  # Keep captures deterministic when the window loses focus.
		var laps: int = main.timing.laps
		var input := Driver.controls(main.car, -3, 18 if laps < 2 else 16)
		main.drive(1.0 / 60, input.x, input.y, 0, true)
		if laps == 2 and main.car.pos.x > -24 and main.car.pos.x < -23.7 and main.car.pos.y < 0:
			await capture("stripe")
		if laps == 3 and int(main.timing.elapsed * 60) in [150, 230, 330]:
			await capture(str(int(main.timing.elapsed * 60)))
		if laps == 3 and main.timing.elapsed > 6:
			main.car.pos += Vector2.from_angle(main.car.travel) * 2
			main.drive(1.0 / 60, 0, 0, 0, true)
			await capture("invalid")
			quit()
			return
	push_error("No ghost lap")
	quit(1)


func capture(label: String) -> void:
	await process_frame
	RenderingServer.force_draw(false)
	var path := "/tmp/palmetto-ghost-%d-%s.png" % [root.size.x, label]
	print(path)
	if root.get_texture().get_image().save_png(path) != OK:
		push_error("Capture failed")
		quit(1)
