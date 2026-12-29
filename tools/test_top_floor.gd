extends SceneTree
## Regression test: the Main Judge Court (Shaheed Minar Road building) is a
## walk-in 4-storey building — the player must be able to walk from the porch
## up the staircase all the way to the top floor, and the upper-floor verandas
## must be open to the outside world (no wall blocking the view to the street).
## Run: godot --headless --path . --script tools/test_top_floor.gd

const FH := 3.8
const STAIR_X_EVEN := -25.95
const STAIR_X_ODD := -29.25
const LANDING_Z := -4.15

var _fail := 0
var _t := 0
var _stage := 0
var _player: CharacterBody3D
var _scene: Node
var _interior: Node3D
var _waypoints: Array = []
var _wp := 0
var _wp_t := 0
var _held := {}
var _floor_y: Array = []


func _fail_msg(m: String) -> void:
	print("FAIL: ", m)
	_fail += 1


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


func _steer(target: Vector3) -> void:
	var p: Vector3 = _player.global_position
	var dx := target.x - p.x
	var dz := target.z - p.z
	_key(KEY_A, dx < -0.18)
	_key(KEY_D, dx > 0.18)
	_key(KEY_S, dz < -0.18)
	_key(KEY_W, dz > 0.18)


func _ray(from: Vector3, to: Vector3) -> Dictionary:
	var space := _interior.get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(from, to)
	return space.intersect_ray(q)


func _physics_process(_d: float) -> bool:
	_t += 1
	if _stage == 0 and _t >= 2:
		var main_stub := Node.new()
		main_stub.name = "Main"
		root.add_child(main_stub)
		var ih := InputHandler.new()
		ih.name = "InputHandler"
		main_stub.add_child(ih)
		_scene = load("res://scenes/environment/landmarks/shaheed_minar_road.tscn").instantiate()
		root.add_child(_scene)
		_interior = _scene.get_node_or_null("MainCourtInterior") as Node3D
		if _interior == null:
			_fail_msg("shaheed_minar_road: missing MainCourtInterior")
			_finish()
			return true
		# The interior sits inside the actual building (not underground).
		if _interior.global_position.distance_to(Vector3(0.0, 0.0, -22.5)) > 0.1:
			_fail_msg("MainCourtInterior is not inside the building (at %s)" % str(_interior.global_position))
		if _scene.get_node_or_null("CourtEntrance") != null:
			_fail_msg("CourtEntrance teleport still present (building must be walk-in)")
		for room in ["RoomCourtroom1", "RoomCourtroom2", "RoomCourtroom3", "RoomCourtroom4",
				"RoomJudgeChamber", "RoomClerkOffice", "RoomRecords", "RoomCorridor",
				"RoomEntranceHall", "RoomStairs", "RoomBalcony", "RoomFloor3", "RoomFloor4", "Spawn"]:
			if _interior.find_child(room, true, false) == null:
				_fail_msg("main court: missing " + room)
		var f4: Node3D = _interior.find_child("RoomFloor4", true, false) as Node3D
		if f4 == null or f4.position.y < 11.5:
			_fail_msg("main court: no top floor marker at ~11.6 m")
		var f3: Node3D = _interior.find_child("RoomFloor3", true, false) as Node3D
		if f3 == null or f3.position.y < 7.5:
			_fail_msg("main court: no 3rd floor marker at ~7.8 m")

		# Temporary ground outside the porch (the world supplies this in game).
		var ground := StaticBody3D.new()
		var gs := BoxShape3D.new()
		gs.size = Vector3(8, 1, 10)
		var gc := CollisionShape3D.new()
		gc.shape = gs
		gc.position = Vector3(0, -0.5, -13)
		ground.add_child(gc)
		_scene.add_child(ground)

		_player = load("res://scenes/player/player.tscn").instantiate()
		root.add_child(_player)
		_player.global_position = Vector3(0, 0.4, -15.2)  # on the porch
		_stage = 1
		_t = 0
	elif _stage == 1 and _t >= 10:
		if _player.global_position.y < -1.0:
			_fail_msg("player fell outside the porch (y=%.2f)" % _player.global_position.y)
		var o := _interior.global_position
		_waypoints = [
			o + Vector3(0, 0, 3.2),                # walk in through the door -> hall
			o + Vector3(STAIR_X_EVEN, 0, 2.6),     # foot of flight 1 (east lane)
			o + Vector3(STAIR_X_EVEN, 3.8, LANDING_Z),  # floor 2 (first upper)
			o + Vector3(STAIR_X_ODD, 3.8, LANDING_Z),   # foot of flight 2 (west lane)
			o + Vector3(STAIR_X_ODD, 7.6, 2.3),    # floor 3
			o + Vector3(STAIR_X_EVEN, 7.6, 2.3),   # foot of flight 3 (east lane)
			o + Vector3(STAIR_X_EVEN, 11.4, LANDING_Z),  # floor 4 (top)
		]
		_wp = 0
		_wp_t = 0
		_stage = 2
		_t = 0
	elif _stage == 2:
		_wp_t += 1
		var target: Vector3 = _waypoints[_wp]
		var p: Vector3 = _player.global_position
		var flat := Vector2(p.x - target.x, p.z - target.z).length()
		# Check arrival on horizontal distance and plausible height.
		if flat < 0.45 and absf(p.y - target.y) < 0.75:
			if _wp == 2 or _wp == 4 or _wp == 6:
				_floor_y.append(p.y)
			_wp += 1
			_wp_t = 0
			if _wp >= _waypoints.size():
				_release_all()
				_stage = 3
				_t = 0
		elif _wp_t > 1000:
			_release_all()
			_fail_msg("stuck walking to waypoint %d %s (player at %s)" % [_wp, str(target), str(p)])
			_finish()
			return true
		else:
			_steer(target)
	elif _stage == 3 and _t >= 3:
		var p: Vector3 = _player.global_position
		print("floor heights reached: ", _floor_y, " final=", p)
		if p.y < 11.3:
			_fail_msg("player did not reach the top floor (y=%.2f)" % p.y)
		if _floor_y.size() < 3 or _floor_y[0] < 3.7 or _floor_y[1] < 7.5 or _floor_y[2] < 11.3:
			_fail_msg("not all floors were reached via the stairs (%s)" % str(_floor_y))
		# Upper-floor verandas must be open to the outside world: a horizontal
		# ray south (towards the street) from each veranda must not hit a wall.
		var o := _interior.global_position
		for f in [1, 2, 3]:
			var y0 := float(f) * FH
			var from := o + Vector3(2.5, y0 + 1.6, 2.2)
			var to := o + Vector3(2.5, y0 + 1.6, 30.0)
			var hit := _ray(from, to)
			if not hit.is_empty():
				var hp: Vector3 = hit.position
				_fail_msg("veranda floor %d blocked from seeing outside (hit at z=%.2f)" % [f, hp.z - o.z])
		_finish()
		return true
	return false


func _finish() -> void:
	print("TOP FLOOR TEST %s" % ("OK" if _fail == 0 else "FAILED"))
	quit(0 if _fail == 0 else 1)
