extends SceneTree
## Regression test: the car must stay upright and turn properly under W+A
## (accelerate + steer) and while braking, instead of flipping over.
## Run: godot --headless --path . --script tools/test_cornering.gd

var _car: VehicleBody3D
var _input: InputHandler
var _driver: Node3D
var _phase := 0
var _frames := 0
var _failures := 0
var _booted := false
var _start_yaw := 0.0
var _min_up := 1.0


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


func _up() -> float:
	return _car.global_transform.basis.y.dot(Vector3.UP)


func _physics_process(_delta: float) -> bool:
	if not _booted:
		_boot()
		return false
	_frames += 1
	_min_up = minf(_min_up, _up())
	match _phase:
		0:
			if _frames == 10:
				_key(KEY_W, true)
				_phase = 1
				_frames = 0
		1:
			if _frames == 120:
				_start_yaw = _car.global_rotation.y
				_key(KEY_A, true)
				_phase = 2
				_frames = 0
		2:
			if _frames == 90:
				var yaw_delta: float = rad_to_deg(absf(angle_difference(_start_yaw, _car.global_rotation.y)))
				print("W+A corner: speed %.1f km/h, yaw turn %.1f deg, up=%.2f (min %.2f) steer=%.1f" % [_car.linear_velocity.length() * 3.6, yaw_delta, _up(), _min_up, _car.steering])
				if _min_up < 0.85:
					_fail("car rolled over while cornering (min up dot %.2f)" % _min_up)
				if yaw_delta < 10.0:
					_fail("car did not turn with W+A (yaw %.1f deg)" % yaw_delta)
				# Now brake while still steering (W+S+A).
				_key(KEY_W, false)
				_key(KEY_S, true)
				_phase = 3
				_frames = 0
		3:
			if _frames == 60:
				print("W/S+A brake: speed %.1f km/h, up=%.2f (min %.2f)" % [_car.linear_velocity.length() * 3.6, _up(), _min_up])
				if _min_up < 0.85:
					_fail("car rolled over while braking and turning (min up dot %.2f)" % _min_up)
				_key(KEY_A, false)
				_key(KEY_S, false)
				print("CORNERING TEST %s" % ("OK" if _failures == 0 else "FAILED"))
				quit(0 if _failures == 0 else 1)
				return true
	return false
