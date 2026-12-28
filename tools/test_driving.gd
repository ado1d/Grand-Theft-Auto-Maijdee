extends SceneTree
## Regression test for GTA-style vehicle controls:
##   W accelerates forward, A steers, S brakes then reverses, and every drivable
##   vehicle exposes a group membership, first-person camera anchor and exit point.
## Run: godot --headless --path . --script tools/test_driving.gd

var _car: VehicleBody3D
var _input: InputHandler
var _driver: Node3D
var _phase := 0
var _frames := 0
var _start_z := 0.0
var _failures := 0
var _booted := false
var _pre_brake_speed := 0.0


func _fail(msg: String) -> void:
	print("FAIL: ", msg)
	_failures += 1


func _initialize() -> void:
	var ground := StaticBody3D.new()
	ground.collision_layer = 1
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(200, 1, 200)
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
	_start_z = _car.position.z
	_booted = true


func _key(code: int, pressed: bool) -> void:
	var ev := InputEventKey.new()
	ev.physical_keycode = code
	ev.keycode = code
	ev.pressed = pressed
	Input.parse_input_event(ev)
	Input.flush_buffered_events()


func _physics_process(_delta: float) -> bool:
	if not _booted:
		_boot()
		return false
	_frames += 1
	var fwd: float = _car.linear_velocity.dot(_car.global_transform.basis.z)
	match _phase:
		0:
			if _frames == 30:
				_key(KEY_W, true)
				_phase = 1
				_frames = 0
		1:
			if _frames == 90:
				var moved: float = _car.global_position.z - _start_z
				print("W 1.5s: moved forward %.2f m, speed %.1f km/h" % [moved, _car.linear_velocity.length() * 3.6])
				if moved < 1.0:
					_fail("W did not move the car forward (moved %.2f m)" % moved)
				_key(KEY_A, true)
				_phase = 2
				_frames = 0
		2:
			if _frames == 45:
				var steer_deg: float = rad_to_deg(_car.steering)
				print("A 0.75s: steering = %.1f deg" % steer_deg)
				# Steering is grip-limited at speed, so require a small positive angle.
				if absf(steer_deg) < 1.0:
					_fail("A did not turn the wheels (steering %.1f)" % steer_deg)
				_key(KEY_A, false)
				_key(KEY_W, false)
				_pre_brake_speed = fwd
				_key(KEY_S, true)
				_phase = 3
				_frames = 0
		3:
			if _frames == 60:
				print("S 1s: forward speed %.2f -> %.2f m/s (braking)" % [_pre_brake_speed, fwd])
				if fwd > _pre_brake_speed * 0.75:
					_fail("S did not brake while moving forward")
				_phase = 4
				_frames = 0
		4:
			if _frames == 240:
				print("S held: forward speed = %.2f m/s (reverse)" % fwd)
				if fwd > -0.5:
					_fail("S did not reverse after stopping (fwd %.2f)" % fwd)
				_key(KEY_S, false)
				_phase = 5
				_frames = 0
		5:
			if _frames == 20:
				for path in ["res://scenes/vehicle/car.tscn", "res://scenes/vehicle/truck.tscn",
						"res://scenes/vehicle/rickshaw.tscn", "res://scenes/vehicle/motorcycle.tscn"]:
					var v: Node = load(path).instantiate()
					root.add_child(v)
					if not v.is_in_group("vehicles"):
						_fail(path + ": not in group 'vehicles'")
					if not v.has_method("get_camera_anchor") or not v.get_node_or_null("CameraAnchor"):
						_fail(path + ": missing first-person camera anchor")
					if not v.has_method("get_exit_position"):
						_fail(path + ": missing exit position")
					var steer_wheels := 0
					for c in v.get_children():
						if c is VehicleWheel3D and c.use_as_steering:
							steer_wheels += 1
					if steer_wheels == 0:
						_fail(path + ": no steering wheel")
					v.queue_free()
				var cam: Camera3D = load("res://scenes/camera/camera.tscn").instantiate()
				root.add_child(cam)
				if not ("first_person" in cam):
					_fail("camera: missing first_person mode")
				else:
					var before: bool = cam.first_person
					cam.toggle_view()
					if cam.first_person == before:
						_fail("camera: toggle_view did not switch mode")
				print("DRIVING TEST %s" % ("OK" if _failures == 0 else "FAILED"))
				quit(0 if _failures == 0 else 1)
				return true
	return false
