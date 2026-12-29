extends SceneTree
## E2E JOURNEY: Roam west along Shaheed Minar Road to the Judge Court,
## walk through its entrance door (teleport trigger) into the interior,
## then walk into the interior exit trigger and return safely to the street.
##
## Runs the REAL main scene (main.tscn) with real key input events.
##
## Run headless:   godot --headless --path . --script tools/e2e_judge_court_door.gd
## Capture shots:  godot --path . --script tools/e2e_judge_court_door.gd -- --shots=.shots/e2e
## Exit code 0 = all journey checks passed.

const ROAM_WEST_FRAMES := 1200   # spawn (x=120) -> near the Judge Court (x~42)
const MAX_STEER_FRAMES := 900
const MAX_INTERIOR_FRAMES := 400
const MAX_SETTLE_FRAMES := 150

var _main: Node
var _player: CharacterBody3D
var _camera: Node3D
var _court: Node3D
var _entrance: Node3D
var _t := 0
var _fail := 0
var _held := {}
var _shots_dir := ""
var _stage := "boot"
var _stage_t := 0
var _entry_pos := Vector3.ZERO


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


func _steer_to(target: Vector3) -> void:
	var p: Vector3 = _player.global_position
	var dx := target.x - p.x
	var dz := target.z - p.z
	_key(KEY_W, dz < -0.22)
	_key(KEY_S, dz > 0.22)
	_key(KEY_A, dx < -0.22)
	_key(KEY_D, dx > 0.22)


func _physics_process(_d: float) -> bool:
	_t += 1
	match _stage:
		"boot":
			if _t >= 3:
				_player = _main.get_node_or_null("Player") as CharacterBody3D
				_camera = _main.get_node_or_null("Camera3D") as Node3D
				_court = _main.get_node_or_null("OpenWorld/JudgeCourt") as Node3D
				if _player == null or _court == null:
					_fail_msg("main scene missing Player or JudgeCourt")
					_finish()
					return true
				_entrance = _court.get_node_or_null("Entrance") as Node3D
				if _entrance == null:
					_fail_msg("JudgeCourt missing Entrance trigger")
					_finish()
					return true
				print("E2E Judge Court start: player=", _player.global_position, " entrance=", _entrance.global_position)
				_stage = "roam_west"
				_stage_t = 0
				_key(KEY_A, true)
		"roam_west":
			# Walk west along the road until roughly in front of the court.
			_stage_t += 1
			if _player.global_position.x <= 46.0 or _stage_t >= ROAM_WEST_FRAMES:
				_release_all()
				print("roam west done: ", _player.global_position)
				_snap("20_near_judge_court")
				_stage = "approach_door"
				_stage_t = 0
		"approach_door":
			# Head for the front door (a point just beyond the trigger, to the north).
			_stage_t += 1
			var p: Vector3 = _player.global_position
			if p.y < -50.0:
				# Door teleport fired — we are inside the Judge Court interior.
				_release_all()
				_entry_pos = p
				print("entered Judge Court interior: ", p)
				_check(p.distance_to(_entrance.global_position) < 120.0, "enter: teleport target is far from the entrance")
				_stage = "interior_settle"
				_stage_t = 0
			elif _stage_t > MAX_STEER_FRAMES:
				_release_all()
				_fail_msg("approach: could not reach the Judge Court door (player at %s)" % str(p))
				_finish()
				return true
			else:
				_steer_to(Vector3(_entrance.global_position.x, 0.0, _entrance.global_position.z - 3.0))
		"interior_settle":
			# Let the camera catch up, peek in first-person for a clean interior
			# screenshot (the chase camera clips the underground interior box),
			# then switch back before walking to the exit.
			_stage_t += 1
			if _stage_t == 16:
				_key(KEY_V, true)
			elif _stage_t == 20:
				_key(KEY_V, false)
			elif _stage_t == 32:
				_snap("21_inside_judge_court")
				_key(KEY_V, true)
			elif _stage_t == 36:
				_key(KEY_V, false)
			elif _stage_t >= 50:
				_stage = "walk_to_exit"
				_stage_t = 0
				_key(KEY_S, true)  # the interior Exit trigger is just south of the spawn point
		"walk_to_exit":
			_stage_t += 1
			if _player.global_position.y > -1.0:
				_release_all()
				print("exited back to street: ", _player.global_position)
				_check(_player.global_position.distance_to(_entrance.global_position) < 8.0,
					"exit: did not return near the entrance (at %s)" % str(_player.global_position))
				_stage = "settle"
				_stage_t = 0
				_entry_pos = _player.global_position
			elif _stage_t > MAX_INTERIOR_FRAMES:
				_release_all()
				_fail_msg("exit: could not reach the interior Exit trigger (player at %s)" % str(_player.global_position))
				_finish()
				return true
		"settle":
			# Stay outside: the door trigger must not bounce the player back in.
			_stage_t += 1
			if _stage_t == 16:
				_key(KEY_V, true)
			elif _stage_t == 20:
				_key(KEY_V, false)
			elif _stage_t == 32:
				_snap("22_back_on_street")
				_key(KEY_V, true)
			elif _stage_t == 36:
				_key(KEY_V, false)
			if _player.global_position.y < -50.0:
				_fail_msg("settle: player was teleported back inside after exiting")
				_finish()
				return true
			if _stage_t >= MAX_SETTLE_FRAMES:
				var p: Vector3 = _player.global_position
				print("settled outside: ", p)
				_check(p.y > -1.0, "settle: player is not on the ground (y=%.2f)" % p.y)
				_check(p.distance_to(_entry_pos) < 2.0, "settle: player drifted after exit (moved %.2f m)" % p.distance_to(_entry_pos))
				_finish()
				return true
	return false


func _finish() -> void:
	_release_all()
	var ok := _fail == 0
	print("E2E JUDGE COURT DOOR JOURNEY %s (%d checks failed)" % ["OK" if ok else "FAILED", _fail])
	quit(0 if ok else 1)
