extends SceneTree
## E2E JOURNEY: Walk to the drivable car -> press F to get in -> drive, steer,
## brake, reverse -> toggle first-person view -> press F to get out -> walk off.
##
## Runs the REAL main scene (main.tscn) and drives the player with real key
## input events. No teleports, no direct calls to game internals.
##
## Run headless:   godot --headless --path . --script tools/e2e_vehicle_tour.gd
## Capture shots:  godot --path . --script tools/e2e_vehicle_tour.gd -- --shots=.shots/e2e
## Exit code 0 = all journey checks passed.

const APPROACH := Vector3(124.2, 0.0, 7.6)   # just south of the drivable car
const MAX_APPROACH_FRAMES := 900
const MAX_TAP_FRAMES := 4

var _main: Node
var _player: CharacterBody3D
var _camera: Node3D
var _car: VehicleBody3D
var _t := 0
var _fail := 0
var _held := {}
var _shots_dir := ""
var _stage := "boot"
var _stage_t := 0

var _drive_start := Vector3.ZERO
var _pre_brake_speed := 0.0
var _rot_before_turn := 0.0
var _steering_peaked := 0.0
var _exit_pos := Vector3.ZERO


func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shots="):
			_shots_dir = arg.substr(8)
			DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(_shots_dir))
	_main = load("res://scenes/main.tscn").instantiate()
	root.add_child(_main)


func _fail_msg(msg: String) -> void:
	print("FAIL: ", msg)
	_fail += 1


func _check(cond: bool, msg: String) -> void:
	if not cond:
		_fail_msg(msg)


func _snap(name: String) -> void:
	if _shots_dir == "":
		return
	var img: Image = root.get_texture().get_image()
	if img == null or img.is_empty():
		return
	img.save_png("%s/%s.png" % [_shots_dir, name])
	print("shot: ", name)


func _key(code: int, pressed: bool) -> void:
	if _held.get(code, false) == pressed:
		return
	_held[code] = pressed
	var ev := InputEventKey.new()
	ev.physical_keycode = code
	ev.keycode = code
	ev.pressed = pressed
	Input.parse_input_event(ev)
	Input.flush_buffered_events()


func _release_all() -> void:
	for code in _held.keys():
		_key(code, false)


func _tap(code: int) -> void:
	_key(code, true)


## Tap a key: hold for a few frames so InputHandler registers just_pressed.
func _process_tap(code: int) -> void:
	_stage_t += 1
	if _stage_t >= MAX_TAP_FRAMES:
		_key(code, false)


## Camera is yaw 0 (looking north, -Z): W = north, S = south, A = west, D = east.
func _steer_to(target: Vector3) -> void:
	var p: Vector3 = _player.global_position
	var dx := target.x - p.x
	var dz := target.z - p.z
	_key(KEY_W, dz < -0.22)
	_key(KEY_S, dz > 0.22)
	_key(KEY_A, dx < -0.22)
	_key(KEY_D, dx > 0.22)


func _fwd_speed() -> float:
	return _car.linear_velocity.dot(_car.global_transform.basis.z)


func _physics_process(_d: float) -> bool:
	_t += 1
	match _stage:
		"boot":
			if _t >= 3:
				_player = _main.get_node_or_null("Player") as CharacterBody3D
				_camera = _main.get_node_or_null("Camera3D") as Node3D
				_car = _main.get_node_or_null("OpenWorld/ShaheedMinarRoad/DriveCar") as VehicleBody3D
				if _player == null or _car == null:
					_fail_msg("main scene missing Player or DriveCar")
					_finish()
					return true
				print("E2E vehicle start: player=", _player.global_position, " car=", _car.global_position)
				_stage = "approach"
				_stage_t = 0
		"approach":
			# Walk over to the parked drivable car.
			_stage_t += 1
			var flat := Vector2(_player.global_position.x - APPROACH.x, _player.global_position.z - APPROACH.z).length()
			var dist_to_car := _player.global_position.distance_to(_car.global_position)
			if flat < 0.4 or dist_to_car < _car.call("get_enter_radius") - 0.3:
				_release_all()
				print("reached car: player=", _player.global_position, " dist=%.2f" % dist_to_car)
				_snap("10_next_to_car")
				_stage = "enter"
				_stage_t = 0
				_tap(KEY_F)
			elif _stage_t > MAX_APPROACH_FRAMES:
				_release_all()
				_fail_msg("approach: could not reach the car (player at %s)" % str(_player.global_position))
				_finish()
				return true
			else:
				_steer_to(APPROACH)
		"enter":
			_process_tap(KEY_F)
			if _stage_t == MAX_TAP_FRAMES + 6:
				if _player.current_vehicle != _car:
					_fail_msg("enter: F did not put the player in the car")
					_finish()
					return true
				print("entered vehicle: ", _car.name)
				_check(_player.visible == false, "enter: player model should be hidden while driving")
				_check(_camera.get("target") == _car, "enter: camera should follow the car while driving")
				_drive_start = _car.global_position
				_snap("11_in_car")
				_stage = "drive"
				_stage_t = 0
				_key(KEY_W, true)
		"drive":
			_stage_t += 1
			if _stage_t == 90:
				var moved := _car.global_position.distance_to(_drive_start)
				var kmh := _car.linear_velocity.length() * 3.6
				print("drive: moved %.2f m, speed %.1f km/h" % [moved, kmh])
				_check(moved > 2.0, "drive: W did not move the car (moved %.2f m)" % moved)
				_check(kmh > 8.0, "drive: car too slow after 1.5 s of W (%.1f km/h)" % kmh)
				_snap("12_driving")
				_rot_before_turn = _car.global_rotation.y
				_key(KEY_A, true)  # steer left while accelerating
				_stage = "steer"
				_stage_t = 0
		"steer":
			_stage_t += 1
			_steering_peaked = maxf(_steering_peaked, absf(float(_car.get("steering"))))
			if _stage_t == 60:
				var turned := absf(wrapf(_car.global_rotation.y - _rot_before_turn, -PI, PI))
				print("steer: heading changed %.1f deg, steering=%.1f deg" % [rad_to_deg(turned), rad_to_deg(float(_car.get("steering")))])
				_check(turned > deg_to_rad(3.0) or _steering_peaked > deg_to_rad(3.0),
					"steer: A did not turn the car (heading %.1f deg, wheels %.1f deg)" % [rad_to_deg(turned), rad_to_deg(_steering_peaked)])
				_key(KEY_A, false)
				_key(KEY_W, false)
				_pre_brake_speed = _fwd_speed()
				_snap("13_steering")
				_key(KEY_S, true)  # brake, then reverse when stopped
				_stage = "brake"
				_stage_t = 0
		"brake":
			_stage_t += 1
			if _stage_t == 60:
				var fwd_after := _fwd_speed()
				print("brake: forward %.2f -> %.2f m/s" % [_pre_brake_speed, fwd_after])
				_check(fwd_after < _pre_brake_speed * 0.8, "brake: S did not slow the car down")
				_stage = "reverse"
				_stage_t = 0
		"reverse":
			_stage_t += 1
			if _stage_t == 240:
				var fwd_rev := _fwd_speed()
				print("reverse: forward speed %.2f m/s" % fwd_rev)
				_check(fwd_rev < -0.5, "reverse: holding S did not reverse the car (%.2f m/s)" % fwd_rev)
				_key(KEY_S, false)
				_stage = "camera"
				_stage_t = 0
		"camera":
			_stage_t += 1
			if _stage_t == 20:
				_key(KEY_V, true)  # toggle first-person view
			if _stage_t == 24:
				_key(KEY_V, false)
			if _stage_t == 35:
				_check(_camera.get("first_person") == true, "camera: V did not switch to first-person view")
				_snap("14_first_person")
				_key(KEY_V, true)
				_stage = "camera_back"
				_stage_t = 0
		"camera_back":
			_stage_t += 1
			if _stage_t == 4:
				_key(KEY_V, false)
			if _stage_t == 30:
				_check(_camera.get("first_person") == false, "camera: V did not switch back to third-person view")
				_stage = "exit"
				_stage_t = 0
				_tap(KEY_F)
		"exit":
			_process_tap(KEY_F)
			if _stage_t == MAX_TAP_FRAMES + 8:
				_check(_player.current_vehicle == null, "exit: F did not get the player out of the car")
				_check(_player.visible == true, "exit: player model should be visible after exiting")
				_check(_player.collision_layer == 1, "exit: player collider not restored after exiting")
				var p: Vector3 = _player.global_position
				_exit_pos = p
				var d := p.distance_to(_car.global_position)
				print("exited: player at ", p, " (%.1f m from car)" % d)
				_check(d < 7.0, "exit: player was placed too far from the car (%.1f m)" % d)
				_snap("15_exited")
				_stage = "walk_off"
				_stage_t = 0
				_key(KEY_W, true)
		"walk_off":
			_stage_t += 1
			if _stage_t == 90:
				_key(KEY_W, false)
				var p: Vector3 = _player.global_position
				var moved := p.distance_to(_exit_pos)
				print("walk off: moved %.2f m, at %s" % [moved, str(p)])
				_check(moved > 1.5, "walk off: player could not walk after exiting the car (moved %.2f m)" % moved)
				_check(p.y > -1.0, "walk off: player fell after exiting (y=%.2f)" % p.y)
				_finish()
				return true
	return false


func _finish() -> void:
	_release_all()
	var ok := _fail == 0
	print("E2E VEHICLE JOURNEY %s (%d checks failed)" % ["OK" if ok else "FAILED", _fail])
	quit(0 if ok else 1)
