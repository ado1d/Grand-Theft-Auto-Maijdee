extends SceneTree
## E2E JOURNEY: On-foot roam -> walk into the Main Judge Court (walk-in building)
## -> climb the stairs to the 4th floor -> descend -> exit back to the street.
##
## Runs the REAL main scene (main.tscn) and drives the player with real key
## input events, exactly like a player would. No teleports, no direct calls.
##
## Run headless:   godot --headless --path . --script tools/e2e_courthouse_stairs.gd
## Capture shots:  godot --path . --script tools/e2e_courthouse_stairs.gd -- --shots=.shots/e2e
## Exit code 0 = all journey checks passed.

const INTERIOR_ORIGIN := Vector3(120.0, 0.0, -22.5)
const STAIR_X_EVEN := -25.95
const STAIR_X_ODD := -29.25
const LANDING_Z := -4.15
const MAX_WP_FRAMES := 1200

var _main: Node
var _player: CharacterBody3D
var _camera: Node3D
var _t := 0
var _fail := 0
var _held := {}
var _shots_dir := ""
var _stage := "boot"
var _stage_t := 0

# Journey waypoints: [label, world_position, expect_floor_y(max allowed delta)]
var _route: Array = []
var _wp := 0
var _start_pos := Vector3.ZERO
var _floors: Array = []
var _roam_moved := 0.0
var _entered_at := Vector3.ZERO
var _exited_at := Vector3.ZERO
var _settle_snap := ""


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


## Camera is yaw 0 (looking north, -Z): W = north, S = south, A = west, D = east.
func _steer(target: Vector3) -> void:
	var p: Vector3 = _player.global_position
	var dx := target.x - p.x
	var dz := target.z - p.z
	_key(KEY_W, dz < -0.22)
	_key(KEY_S, dz > 0.22)
	_key(KEY_A, dx < -0.22)
	_key(KEY_D, dx > 0.22)


func _arrived(target: Vector3) -> bool:
	var p: Vector3 = _player.global_position
	var flat := Vector2(p.x - target.x, p.z - target.z).length()
	return flat < 0.5 and absf(p.y - target.y) < 0.8


func _setup_route() -> void:
	var o := INTERIOR_ORIGIN
	# Climb: foot of flight 1 -> floor 2 -> floor 3 -> floor 4 (top).
	var climb := [
		["foot of stairs (floor 1)", o + Vector3(STAIR_X_EVEN, 0.0, 2.6)],
		["floor 2 landing", o + Vector3(STAIR_X_EVEN, 3.8, LANDING_Z)],
		["floor 2 foot (west lane)", o + Vector3(STAIR_X_ODD, 3.8, LANDING_Z)],
		["floor 3 landing", o + Vector3(STAIR_X_ODD, 7.6, 2.3)],
		["floor 3 foot (east lane)", o + Vector3(STAIR_X_EVEN, 7.6, 2.3)],
		["floor 4 (top) landing", o + Vector3(STAIR_X_EVEN, 11.4, LANDING_Z)],
	]
	# Descend: retrace the staircase back down to the hall.
	var descend := [
		["down: floor 3 foot", o + Vector3(STAIR_X_EVEN, 7.6, 2.3)],
		["down: floor 3 landing", o + Vector3(STAIR_X_ODD, 7.6, 2.3)],
		["down: floor 2 landing", o + Vector3(STAIR_X_ODD, 3.8, LANDING_Z)],
		["down: floor 2 foot", o + Vector3(STAIR_X_EVEN, 3.8, LANDING_Z)],
		["down: stairs foot (hall)", o + Vector3(STAIR_X_EVEN, 0.0, 2.6)],
		["down: entrance hall", o + Vector3(0.0, 0.0, 2.9)],
	]
	var out_route := [
		["porch (outside)", o + Vector3(0.0, 0.0, 8.4)],
		["street", o + Vector3(0.0, 0.0, 13.0)],
	]
	_route = []
	for r in climb:
		_route.append(r)
	for r in descend:
		_route.append(r)
	for r in out_route:
		_route.append(r)


func _physics_process(_d: float) -> bool:
	_t += 1
	match _stage:
		"boot":
			if _t >= 3:
				_player = _main.get_node_or_null("Player") as CharacterBody3D
				_camera = _main.get_node_or_null("Camera3D") as Node3D
				if _player == null:
					_fail_msg("main scene has no Player")
					_finish()
					return true
				_start_pos = _player.global_position
				print("E2E start: player at ", _start_pos)
				_stage = "roam"
				_stage_t = 0
				_key(KEY_W, true)
		"roam":
			# Roam north along Shaheed Minar Road toward the courthouse.
			_stage_t += 1
			_roam_moved = _player.global_position.distance_to(_start_pos)
			if _stage_t == 180:
				_snap("01_roam_road")
				_key(KEY_D, true)
				_key(KEY_W, false)
			if _stage_t == 210:
				_key(KEY_D, false)
				_key(KEY_W, true)
			if _stage_t >= 300:
				_key(KEY_W, false)
				_check(_roam_moved > 12.0, "roam: player did not move along the road (%.2f m)" % _roam_moved)
				_check(_player.global_position.y > -1.0, "roam: player fell through the world")
				print("roam: moved %.1f m, at %s" % [_roam_moved, str(_player.global_position)])
				# Now walk back to the doorway and into the walk-in courthouse.
				_release_all()
				_stage = "enter_building"
				_stage_t = 0
		"enter_building":
			# Walk to the courthouse door (north), steering back onto the centre line.
			_stage_t += 1
			var p: Vector3 = _player.global_position
			if p.z < INTERIOR_ORIGIN.z + 2.6:
				_release_all()
				_entered_at = p
				print("entered building: at ", p)
				_check(p.x > INTERIOR_ORIGIN.x - 32.0 and p.x < INTERIOR_ORIGIN.x + 32.0,
					"enter building: player not inside the courthouse footprint (x=%.1f)" % p.x)
				_check(p.y > -0.5 and p.y < 1.0, "enter building: unexpected floor height y=%.2f" % p.y)
				_setup_route()
				_wp = 0
				_settle_snap = "02_inside_hall"
				_stage = "settle_snap"
				_stage_t = 0
			elif _stage_t > 900:
				_release_all()
				_fail_msg("enter building: could not walk into the courthouse (stuck at %s)" % str(p))
				_finish()
				return true
			else:
				_steer(Vector3(INTERIOR_ORIGIN.x, 0.0, INTERIOR_ORIGIN.z + 1.0))
		"waypoints":
			_stage_t += 1
			var target: Vector3 = _route[_wp][1]
			if _arrived(target):
				print("reached waypoint %d: %s at %s" % [_wp, _route[_wp][0], str(_player.global_position)])
				# Record floor heights on the 3 climb landings.
				if _wp == 1 or _wp == 3 or _wp == 5:
					_floors.append(_player.global_position.y)
				if _wp == 5:
					_settle_snap = "03_top_floor"
				if _wp == 10:
					_settle_snap = "04_back_down_hall"
				_wp += 1
				_stage_t = 0
				if _settle_snap != "":
					_release_all()
					_stage = "settle_snap"
				elif _wp >= _route.size():
					_release_all()
					_stage = "verify"
			elif _stage_t > MAX_WP_FRAMES:
				_release_all()
				_fail_msg("waypoint %d (%s): stuck at %s (target %s)" % [_wp, _route[_wp][0], str(_player.global_position), str(target)])
				_finish()
				return true
			else:
				_steer(target)
		"settle_snap":
			# Let the camera settle, peek in first-person for a clean interior
			# shot (the third-person camera clips into walls in tight rooms),
			# then switch back to third-person and continue the journey.
			_stage_t += 1
			if _stage_t == 16:
				_key(KEY_V, true)
			elif _stage_t == 20:
				_key(KEY_V, false)
			elif _stage_t == 32:
				_snap(_settle_snap)
				_key(KEY_V, true)
			elif _stage_t == 36:
				_key(KEY_V, false)
			elif _stage_t >= 50:
				_settle_snap = ""
				if _wp >= _route.size():
					_stage = "verify"
				else:
					_stage = "waypoints"
				_stage_t = 0
		"verify":
			_stage_t += 1
			if _stage_t == 2:
				var p: Vector3 = _player.global_position
				_exited_at = p
				_snap("05_back_on_street")
				print("final position: ", p, " floors reached: ", _floors)
				_check(_floors.size() == 3, "verify: missing floor-height samples")
				if _floors.size() == 3:
					_check(_floors[0] > 3.2, "stairs: floor 2 not reached (y=%.2f)" % _floors[0])
					_check(_floors[1] > 7.0, "stairs: floor 3 not reached (y=%.2f)" % _floors[1])
					_check(_floors[2] > 11.0, "stairs: floor 4 top not reached (y=%.2f)" % _floors[2])
				_check(p.z > INTERIOR_ORIGIN.z + 8.0, "exit: player not back outside on the street (z=%.2f)" % p.z)
				_check(p.y > -1.0 and p.y < 1.5, "exit: player not on the ground (y=%.2f)" % p.y)
				_check(p.distance_to(_start_pos) > 1.0, "journey: never returned near spawn — expected street south of building")
				_finish()
				return true
	return false


func _finish() -> void:
	_release_all()
	var ok := _fail == 0
	print("E2E COURTHOUSE+STAIRS JOURNEY %s (%d checks failed)" % ["OK" if ok else "FAILED", _fail])
	quit(0 if ok else 1)
