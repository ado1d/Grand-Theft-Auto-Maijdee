extends SceneTree
## E2E JOURNEY: Walk up to a residential house on the street, step through its
## front door (teleport trigger) into the house interior, then walk into the
## interior Exit trigger and return safely to the street.
##
## Runs the REAL main scene (main.tscn) with real key input events.
## The test starts the player at the pavement in front of HouseEntrance1
## (journey setup), then everything is done by walking with the keyboard.
##
## Run headless:   godot --headless --path . --script tools/e2e_house_entry.gd
## Capture shots:  godot --path . --script tools/e2e_house_entry.gd -- --shots=.shots/e2e
## Exit code 0 = all journey checks passed.

const MAX_APPROACH_FRAMES := 400
const MAX_INTERIOR_FRAMES := 400
const MAX_SETTLE_FRAMES := 150

var _main: Node
var _player: CharacterBody3D
var _camera: Node3D
var _chunk: Node3D
var _entrance: Node3D
var _t := 0
var _fail := 0
var _held := {}
var _shots_dir := ""
var _stage := "boot"
var _stage_t := 0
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
				_chunk = _main.get_node_or_null("OpenWorld/ResidentialChunk") as Node3D
				if _player == null or _chunk == null:
					_fail_msg("main scene missing Player or ResidentialChunk")
					_finish()
					return true
				_entrance = _chunk.get_node_or_null("HouseEntrance1") as Node3D
				if _entrance == null:
					_fail_msg("ResidentialChunk missing HouseEntrance1")
					_finish()
					return true
				# Journey setup: stand on the street in front of HouseEntrance1.
				_player.global_position = _entrance.global_position + Vector3(0.0, 0.6, 3.0)
				_player.velocity = Vector3.ZERO
				print("E2E house start: player=", _player.global_position, " door=", _entrance.global_position)
				_stage = "approach"
				_stage_t = 0
		"approach":
			_stage_t += 1
			var p: Vector3 = _player.global_position
			if p.y < -50.0:
				# Door teleport fired — inside the house interior.
				_release_all()
				print("entered house interior: ", p)
				_check(p.distance_to(_entrance.global_position) < 120.0, "enter: teleport target is near the entrance")
				_stage = "interior_settle"
				_stage_t = 0
			elif _stage_t > MAX_APPROACH_FRAMES:
				_release_all()
				_fail_msg("approach: could not walk through the house door (player at %s)" % str(p))
				_finish()
				return true
			else:
				_steer_to(Vector3(_entrance.global_position.x, 0.0, _entrance.global_position.z - 2.5))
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
				_snap("30_inside_house")
				_key(KEY_V, true)
			elif _stage_t == 36:
				_key(KEY_V, false)
			elif _stage_t >= 50:
				_stage = "walk_to_exit"
				_stage_t = 0
				_key(KEY_S, true)  # interior Exit is just south of the spawn point
		"walk_to_exit":
			_stage_t += 1
			if _player.global_position.y > -1.0:
				_release_all()
				_exit_pos = _player.global_position
				print("exited house to street: ", _exit_pos)
				_check(_exit_pos.distance_to(_entrance.global_position) < 8.0,
					"exit: did not return near the house door (at %s)" % str(_exit_pos))
				_stage = "settle"
				_stage_t = 0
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
				_snap("31_back_on_street")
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
				_check(p.distance_to(_exit_pos) < 2.0, "settle: player drifted after exit (moved %.2f m)" % p.distance_to(_exit_pos))
				_finish()
				return true
	return false


func _finish() -> void:
	_release_all()
	var ok := _fail == 0
	print("E2E HOUSE ENTRY JOURNEY %s (%d checks failed)" % ["OK" if ok else "FAILED", _fail])
	quit(0 if ok else 1)
