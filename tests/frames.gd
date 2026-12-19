extends SceneTree


# Run with a graphical display and --resolution WIDTHxHEIGHT.
func _initialize() -> void:
	var main := preload("res://scenes/main.tscn").instantiate()
	main.record_path = ""
	root.add_child(main)
	await create_timer(1.0).timeout
	main.set_physics_process(false)
	main.paused = false  # Render the driving HUD even if the capture window starts in the background.
	main.reset()
	for i in 211:
		if i in [0, 175, 210]:
			await capture(i)
		main.car.step(1.0 / 60, .68 if i >= 150 else 0.0, 1, 0)
		main._present(1.0 / 60)
	main.reset()
	for i in 734:
		preload("res://tests/handling.gd").follow(main.car, 4.0)
		main._present(1.0 / 60)
		if i in [370, 733]:
			await capture(i)
	quit()


func capture(frame: int) -> void:
	await RenderingServer.frame_post_draw
	var path := "/tmp/palmetto-%d-%d.png" % [root.size.x, frame]
	print(path)
	if root.get_texture().get_image().save_png(path) != OK:
		push_error("Frame write failed")
		quit(1)
