extends SceneTree
## Regression test: steering direction must match the input.
## The car faces +X (landmark orientation); with +Y up and forward +X,
## a LEFT turn increases rotation.y and a RIGHT turn decreases it.
## Pressing A (left) must increase yaw; pressing D (right) must decrease it.
## Run: godot --headless --path . --script tools/test_steering_direction.gd

var _failures := 0
var _input: InputHandler
var _booted := false
var _case := 0  # 0 = A/left, 1 = D/right
var _car: VehicleBody3D
var _driver: Node3D
var _frames := 0
var _phase := 0
var _start_yaw := 0.0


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


func _key(code: int, pressed: bool) -> void:
	var ev := InputEventKey.new()
	ev.physical_keycode = code
	ev.keycode = code
	ev.pressed = pressed
	Input.parse_input_event(ev)
	Input.flush_buffered_events()


func _boot_case() -> void:
	_input = InputHandler.new()
	root.add_child(_input)
	_car = load("res://scenes/vehicle/car.tscn").instantiate()
	root.add_child(_car)
	_car.position = Vector3(0, 0.4, 0)
	_car.rotation.y = PI * 0.5  # face +X like the landmark car
	_car.input_handler = _input
	_driver = Node3D.new()
	root.add_child(_driver)
	_car.enter_vehicle(_driver)
	_phase = 0
	_frames = 0
	_start_yaw = 0.0


func _teardown_case() -> void:
	_car.queue_free()
	_driver.queue_free()
	_input.queue_free()


func _physics_process(_delta: float) -> bool:
	if not _booted:
		_booted = true
		_boot_case()
		return false
	_frames += 1
	if _phase == 0:
		if _frames == 5:
			_key(KEY_W, true)
			_phase = 1
			_frames = 0
	elif _phase == 1:
		if _frames == 45:
			_start_yaw = _car.global_rotation.y
			_key(KEY_A if _case == 0 else KEY_D, true)
			_phase = 2
			_frames = 0
	elif _phase == 2:
		if _frames == 50:
			var delta_deg: float = rad_to_deg(angle_difference(_start_yaw, _car.global_rotation.y))
			var pressed := "A (left)" if _case == 0 else "D (right)"
			print("%s -> yaw delta %.1f deg, steering %.1f deg, z=%.2f" % [pressed, delta_deg, rad_to_deg(_car.steering), _car.global_position.z])
			if _case == 0 and delta_deg < 3.0:
				_fail("pressing A should turn LEFT (yaw increases), got %.1f" % delta_deg)
			if _case == 1 and delta_deg > -3.0:
				_fail("pressing D should turn RIGHT (yaw decreases), got %.1f" % delta_deg)
			_key(KEY_A if _case == 0 else KEY_D, false)
			_teardown_case()
			_case += 1
			if _case > 1:
				print("STEERING DIRECTION TEST %s" % ("OK" if _failures == 0 else "FAILED"))
				quit(0 if _failures == 0 else 1)
				return true
			_boot_case()
	return false
