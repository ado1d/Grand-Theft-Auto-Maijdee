extends SceneTree
## E2E JOURNEY: Roaming on foot — walk, sprint, jump, and toggle the
## first-person camera while walking around the open world.
##
## Runs the REAL main scene (main.tscn) with real key input events.
##
## Run headless:   godot --headless --path . --script tools/e2e_roam_mechanics.gd
## Capture shots:  godot --path . --script tools/e2e_roam_mechanics.gd -- --shots=.shots/e2e
## Exit code 0 = all journey checks passed.

const WALK_SPEED_MIN := 3.0
const SPRINT_SPEED_MIN := 5.5

var _main: Node
var _player: CharacterBody3D
var _camera: Node3D
var _t := 0
var _fail := 0
var _held := {}
var _shots_dir := ""
var _stage := "boot"
var _stage_t := 0

var _walk_speed := 0.0
var _sprint_speed := 0.0
var _jump_floor_y := 0.0
var _jump_peak_y := 0.0
var _fpp_start := Vector3.ZERO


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


func _horiz_speed() -> float:
	return Vector2(_player.velocity.x, _player.velocity.z).length()


func _physics_process(_d: float) -> bool:
	_t += 1
	match _stage:
		"boot":
			if _t >= 5:
				_player = _main.get_node_or_null("Player") as CharacterBody3D
				_camera = _main.get_node_or_null("Camera3D") as Node3D
				if _player == null or _camera == null:
					_fail_msg("main scene missing Player or Camera3D")
					_finish()
					return true
				_check(_player.is_on_floor() or _player.global_position.y < 1.4,
					"boot: player did not start on the ground (y=%.2f)" % _player.global_position.y)
				_snap("40_roam_start")
				_stage = "walk"
				_stage_t = 0
				_key(KEY_W, true)
		"walk":
			# Normal walking along the road.
			_stage_t += 1
			if _stage_t == 90:
				_walk_speed = _horiz_speed()
				print("walk: speed %.2f m/s" % _walk_speed)
				_check(_walk_speed > WALK_SPEED_MIN, "walk: too slow (%.2f m/s)" % _walk_speed)
				_check(_player.is_sprinting == false, "walk: sprinting without Shift")
				_key(KEY_SHIFT, true)  # sprint
				_stage = "sprint"
				_stage_t = 0
		"sprint":
			_stage_t += 1
			if _stage_t == 90:
				_sprint_speed = _horiz_speed()
				print("sprint: speed %.2f m/s" % _sprint_speed)
				_check(_player.is_sprinting, "sprint: Shift did not enable sprint")
				_check(_sprint_speed > SPRINT_SPEED_MIN, "sprint: not faster than walking (%.2f m/s)" % _sprint_speed)
				_check(_sprint_speed > _walk_speed + 1.0, "sprint: speed did not increase (%.2f -> %.2f)" % [_walk_speed, _sprint_speed])
				_snap("41_sprinting")
				_release_all()
				_stage = "stop"
				_stage_t = 0
		"stop":
			# Let friction stop the player before jumping.
			_stage_t += 1
			if _stage_t == 45:
				_jump_floor_y = _player.global_position.y
				_jump_peak_y = _jump_floor_y
				_key(KEY_SPACE, true)
				_stage = "jump"
				_stage_t = 0
		"jump":
			_stage_t += 1
			_jump_peak_y = maxf(_jump_peak_y, _player.global_position.y)
			if _stage_t == 4:
				_key(KEY_SPACE, false)
			if _stage_t == 130:
				print("jump: floor y=%.2f peak y=%.2f (rose %.2f m)" % [_jump_floor_y, _jump_peak_y, _jump_peak_y - _jump_floor_y])
				_check(_jump_peak_y - _jump_floor_y > 0.6, "jump: player did not leave the ground (rose %.2f m)" % (_jump_peak_y - _jump_floor_y))
				_check(absf(_player.global_position.y - _jump_floor_y) < 0.25,
					"jump: player did not land back on the ground (y=%.2f)" % _player.global_position.y)
				_snap("42_after_jump")
				_stage = "fpp_toggle"
				_stage_t = 0
				_key(KEY_V, true)
		"fpp_toggle":
			_stage_t += 1
			if _stage_t == 4:
				_key(KEY_V, false)
			if _stage_t == 20:
				_check(_camera.get("first_person") == true, "camera: V did not switch to first-person on foot")
				_fpp_start = _player.global_position
				_snap("43_first_person_roam")
				_stage = "fpp_walk"
				_stage_t = 0
				_key(KEY_W, true)
		"fpp_walk":
			_stage_t += 1
			if _stage_t == 90:
				_key(KEY_W, false)
				var moved := _player.global_position.distance_to(_fpp_start)
				print("first-person walk: moved %.2f m" % moved)
				_check(moved > 1.5, "first-person walk: player could not walk in FPP (moved %.2f m)" % moved)
				_stage = "tpp_back"
				_stage_t = 0
				_key(KEY_V, true)
		"tpp_back":
			_stage_t += 1
			if _stage_t == 4:
				_key(KEY_V, false)
			if _stage_t == 20:
				_check(_camera.get("first_person") == false, "camera: V did not switch back to third-person")
				_finish()
				return true
	return false


func _finish() -> void:
	_release_all()
	var ok := _fail == 0
	print("E2E ROAM MECHANICS JOURNEY %s (%d checks failed)" % ["OK" if ok else "FAILED", _fail])
	quit(0 if ok else 1)
