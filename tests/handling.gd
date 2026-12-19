extends SceneTree

const Drive = preload("res://scripts/drive.gd")
const Oval = preload("res://scripts/oval.gd")
const DT := 1.0 / 60
var failed := false


func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failed = true


func _initialize() -> void:
	run_laps()
	check_spin_recovery()
	var low := 0.0
	for gas in [0.35, 0.95]:
		var car := entry()
		for i in 60:
			car.step(DT, 0.68, gas, 0)
		check(car.contacts == 0 and car.heading > .7 and car.speed > 19, "Corner entry")
		if gas < .5:
			low = car.slip
		else:
			check(car.slip > low + .18 and not car.spinning, "Throttle must change slip")
		print(
			(
				"gas %.2f yaw %.1f speed %.2f slip %.1f"
				% [gas, rad_to_deg(car.heading), car.speed, rad_to_deg(car.slip)]
			)
		)
	var slide := entry()
	for i in 45:
		slide.step(DT, 1, 1, 0)
	check(slide.slip > .48 and not slide.spinning, "No slide")
	print("slide degrees ", rad_to_deg(slide.slip))
	for i in 44:
		slide.step(DT, -0.6, 0, 0)
	print("caught degrees ", rad_to_deg(slide.slip))
	check(absf(slide.slip) < .08 and not slide.spinning and slide.contacts == 0, "Catch failed")
	var sustained := entry()
	for i in 75:
		sustained.step(DT, .58, .8, 0)
		if i >= 35:
			check(
				sustained.slip > deg_to_rad(10) and sustained.slip < .5 and sustained.contacts == 0,
				"Slide not sustained"
			)
	print("sustained degrees ", rad_to_deg(sustained.slip))
	var spin := entry()
	for i in 120:
		spin.step(DT, 1, 1, 0)
		if spin.spinning:
			print("spin tick ", i + 1, " ", spin.contacts)
			break
	check(spin.spinning and spin.contacts == 0, "No unassisted spin")
	for i in 45:
		spin.step(DT, 0, 0, 0)
	print("spin heading ", rad_to_deg(spin.heading), " contacts ", spin.contacts)
	check(spin.heading > PI, "Spin did not rotate")
	var braking := entry()
	for i in 100:
		braking.step(DT, 0, 0, 1)
	check(braking.speed == 0 and braking.load_front > .5, "Braking")
	var wall := Drive.new()
	for i in 250:
		wall.step(DT, 0, 1, 0)
	check(wall.contacts > 0 and Oval.radial(wall.pos).length() < Oval.RADIUS + 9, "Wall contact")
	quit(1 if failed else 0)


func entry() -> Drive:
	var car := Drive.new()
	for i in 150:
		car.step(DT, 0, 1, 0)
	return car


func run_laps() -> void:
	var car := Drive.new()
	var laps := 0
	var corners := 0
	var worst := 0.0
	for i in 40000:
		var radial := Oval.radial(car.pos)
		var lane := radial.length() - Oval.RADIUS
		var target := -4.0 if laps < 10 else 4.0
		var previous := car.pos
		follow(car, target)
		worst = maxf(worst, absf(lane))
		if previous.y * car.pos.y <= 0 and previous.y != car.pos.y:
			corners += 1
			check(absf(lane - target) < 1.5, "Missed target groove")
		if previous.x < 0 and car.pos.x >= 0 and car.pos.y < 0:
			laps += 1
			if laps == 20:
				break
	print("laps ", laps, " contacts ", car.contacts, " max offset ", worst)
	check(laps == 20 and corners == 40 and car.contacts == 0, "Endurance drive failed")


static func follow(car: Drive, target: float) -> void:
	var input := controls(car, target)
	car.step(DT, input.x, input.y, 0, true)


static func controls(car: Drive, target: float, speed := 18.0) -> Vector2:
	var lane := Oval.radial(car.pos).length() - Oval.RADIUS
	var ahead := car.pos + Vector2.from_angle(car.travel) * car.speed * 0.42
	var tangent := Oval.radial(ahead).angle() + PI / 2
	var error := wrapf(tangent - car.travel, -PI, PI)
	var steer := clampf(error * 1.65 + (lane - target) * 0.088, -1, 1)
	var gas := clampf(0.34 + (speed - car.speed) * 0.18, 0, 1)
	return Vector2(steer, gas)


func check_spin_recovery() -> void:
	var car := Drive.new()
	var peak := 0.0
	var reversed := false
	for tick in range(1, 382):
		car.step(DT, 1 if tick > 120 and tick <= 286 else 0, 1, 0)
		peak = maxf(peak, absf(car.slip))
		if car.spinning and car.yaw_rate < 0:
			reversed = true
		if tick == 321:
			print("tick 321 slip ", rad_to_deg(car.slip), " speed ", car.speed, " rpm ", car.rpm)
			check(
				absf(car.slip) < .3 and car.speed > 8 and car.rpm < 6000,
				"Spin persisted"
			)
	check(peak > 3 and peak <= PI and not reversed, "Spin changed direction or exceeded half-turn slip")
	print("tick 381 speed ", car.speed)
	check(not car.spinning and car.speed > 8, "Could not drive away after spin")

	# A nearly stopped car can steer even after contact leaves travel facing backward.
	var crawl := Drive.new()
	crawl.heading = TAU
	crawl.travel = PI
	crawl.slip = PI
	for i in 15:
		crawl.step(DT, -1, 1, 0)
	check(crawl.speed > 2 and crawl.heading < TAU and absf(crawl.slip) < .1, "Low-speed steering")
