extends SceneTree
## Regression test: holding W+A (turn while accelerating) must not act like a
## brake — the car should keep most of its speed through the turn.
## Run: godot --headless --path . --script tools/test_turning_speed.gd

var _car: VehicleBody3D
var _input: InputHandler
var _driver: Node3D
var _t := 0
var _failures := 0
var _booted := false
var _speed_before := 0.0


func _fail(m: String) -> void:
	print("FAIL: ", m)
	_failures += 1


func _initialize() -> void:
	var ground := StaticBody3D.new()
	ground.collision_layer = 1
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(400, 1, 400)
	cs.shape = box
	cs.position = Vector3(0, -0.5, 0)
	ground.add_child(cs)
	root.add_child(ground)


func _boot() -> void:
	_input = InputHandler.new()
	root.add_child(_input)
	_car = load("res://scenes/vehicle/car.tscn").instantiate()
	root.add_child(_car)
	_car.position = Vector3(0, 0.4, 0)
	_car.input_handler = _input
	_driver = Node3D.new()
	root.add_child(_driver)
	_car.enter_vehicle(_driver)
	_booted = true


func _key(code: int, pressed: bool) -> void:
	var ev := InputEventKey.new()
	ev.physical_keycode = code
	ev.keycode = code
	ev.pressed = pressed
	Input.parse_input_event(ev)
	Input.flush_buffered_events()


func _physics_process(_d: float) -> bool:
	if not _booted:
		_boot()
		return false
	_t += 1
	if _t == 15:
		_key(KEY_W, true)
	if _t == 90:
		_speed_before = _car.linear_velocity.length()
		print("before turn: %.1f km/h" % (_speed_before * 3.6))
		_key(KEY_A, true)
	if _t == 150:
		var after: float = _car.linear_velocity.length()
		var yaw: float = rad_to_deg(_car.global_rotation.y)
		print("after 1s W+A: %.1f km/h (%.0f%% of before), yaw=%.1f deg" % [after * 3.6, after / maxf(_speed_before, 0.01) * 100.0, yaw])
		if after < _speed_before * 0.6:
			_fail("turning while accelerating drops speed to %.0f%% of before (feels like braking)" % (after / maxf(_speed_before, 0.01) * 100.0))
		if absf(yaw) < 5.0:
			_fail("car did not actually turn (yaw %.1f)" % yaw)
		_key(KEY_A, false)
		_key(KEY_W, false)
		print("TURNING SPEED TEST %s" % ("OK" if _failures == 0 else "FAILED"))
		quit(0 if _failures == 0 else 1)
		return true
	return false
