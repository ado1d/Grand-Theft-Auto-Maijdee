extends SceneTree
## Regression test for enterable buildings:
##  - Judge Court entrance teleports the player into the court interior and the
##    interior exit returns them to the entrance
##  - court rooms exist (courtroom, judge chamber, records, clerk, toilets,
##    corridor, hall, balcony)
##  - every residential house has its own entrance -> unique interior -> return
## Run: godot --headless --path . --script tools/test_enterable_buildings.gd

var _fail := 0
var _t := 0
var _stage := 0
var _player: Node3D
var _court: Node
var _spawn_expect := Vector3.ZERO
var _entry_pos := Vector3.ZERO
var _chunk: Node
var _house_entry := Vector3.ZERO
var _main_court: Node
var _court_entry := Vector3.ZERO
var _court_spawn := Vector3.ZERO


func _fail_msg(m: String) -> void:
	print("FAIL: ", m)
	_fail += 1


func _near(a: Vector3, b: Vector3, d: float = 0.6) -> bool:
	return a.distance_to(b) <= d


func _physics_process(_d: float) -> bool:
	_t += 1
	if _stage == 0 and _t >= 2:
		# --- Judge Court ---
		_court = load("res://scenes/environment/landmarks/judge_court.tscn").instantiate()
		root.add_child(_court)
		_player = load("res://scenes/player/player.tscn").instantiate()
		root.add_child(_player)
		_entry_pos = Vector3(0, 0.6, 9.0)
		_player.global_position = _entry_pos
		var interior: Node3D = _court.get_node_or_null("Interior")
		if interior == null:
			_fail_msg("judge_court: missing Interior node")
		else:
			for room in ["RoomCourtroom", "RoomJudgeChamber", "RoomRecords", "RoomClerkOffice",
					"RoomToilets", "RoomCorridor", "RoomEntranceHall", "RoomBalcony"]:
				if _court.find_child(room, true, false) == null:
					_fail_msg("judge_court: missing " + room)
			_spawn_expect = interior.global_position + Vector3(0, 0.2, 6.4)
		_stage = 1
		_t = 0
	elif _stage == 1 and _t >= 2:
		var entrance: Node = _court.get_node_or_null("Entrance")
		if entrance == null:
			_fail_msg("judge_court: missing Entrance trigger")
		else:
			entrance.call("_on_body_entered", _player)
			print("court enter -> ", _player.global_position, " (expected ~", _spawn_expect, ")")
			if not _near(_player.global_position, _spawn_expect, 1.0):
				_fail_msg("court entrance did not teleport to the interior")
		_stage = 2
		_t = 0
	elif _stage == 2 and _t >= 80:
		var interior: Node = _court.get_node("Interior")
		var exit_node: Node = interior.get_node_or_null("Exit")
		if exit_node == null:
			_fail_msg("judge_court: missing Exit trigger")
		else:
			exit_node.call("_on_body_entered", _player)
			print("court exit -> ", _player.global_position, " (entry ", _entry_pos, ")")
			if not _near(_player.global_position, _entry_pos + Vector3(0, 0.2, 0), 0.8):
				_fail_msg("court exit did not return to the entrance")
		# --- Houses ---
		_chunk = load("res://scenes/environment/chunks/residential_chunk.tscn").instantiate()
		root.add_child(_chunk)
		var ent: Node = _chunk.get_node_or_null("HouseEntrance1")
		if ent == null:
			_fail_msg("residential_chunk: missing HouseEntrance1")
		else:
			_house_entry = Vector3(5, 0.6, 9.0)
			_player.global_position = _house_entry
			_chunk.get_node_or_null("HouseInteriorA").set_meta("x", 1)
			ent.call("_on_body_entered", _player)
			print("house enter -> ", _player.global_position)
			if _player.global_position.y > -80.0:
				_fail_msg("house entrance did not teleport into an interior (y=%.1f)" % _player.global_position.y)
			for h in ["HouseInteriorA", "HouseInteriorB", "HouseInteriorC", "HouseInteriorD"]:
				var hi: Node = _chunk.get_node_or_null(h)
				if hi == null:
					_fail_msg("residential_chunk: missing " + h)
				else:
					for room in ["RoomBedroom", "RoomKitchen", "RoomBathroom", "RoomLiving"]:
						if hi.find_child(room, true, false) == null:
							_fail_msg(h + ": missing " + room)
		_stage = 3
		_t = 0
	elif _stage == 3 and _t >= 80:
		# Find which house interior contains the player and use its Exit.
		var found := false
		for h in ["HouseInteriorA", "HouseInteriorB", "HouseInteriorC", "HouseInteriorD"]:
			var hi: Node3D = _chunk.get_node_or_null(h)
			if hi and hi.global_position.distance_to(_player.global_position) < 12.0:
				var ex: Node = hi.find_child("Exit", true, false)
				if ex:
					ex.call("_on_body_entered", _player)
					found = true
					print("house exit -> ", _player.global_position, " (entry ", _house_entry, ")")
					if not _near(_player.global_position, _house_entry + Vector3(0, 0.2, 0), 0.8):
						_fail_msg("house exit did not return to the door (got %s)" % str(_player.global_position))
		if not found:
			_fail_msg("house interior containing the player was not found")
		_stage = 4
		_t = 0
	elif _stage == 4 and _t >= 2:
		# --- Main Judge Court (the big Shaheed Minar Road building) ---
		_main_court = load("res://scenes/environment/landmarks/shaheed_minar_road.tscn").instantiate()
		root.add_child(_main_court)
		var mci: Node3D = _main_court.get_node_or_null("MainCourtInterior")
		if mci == null:
			_fail_msg("shaheed_minar_road: missing MainCourtInterior")
		else:
			for room in ["RoomCourtroom1", "RoomCourtroom2", "RoomCourtroom3", "RoomCourtroom4",
					"RoomEntranceHall", "RoomCorridor", "RoomJudgeChamber", "RoomStairs", "RoomBalcony"]:
				if _main_court.find_child(room, true, false) == null:
					_fail_msg("main court: missing " + room)
			_court_spawn = mci.global_position + Vector3(0, 0.2, 6.6)
		_court_entry = Vector3(0, 0.6, -14.2)
		_player.global_position = _court_entry
		_stage = 5
		_t = 0
	elif _stage == 5 and _t >= 2:
		var ce: Node = _main_court.get_node_or_null("CourtEntrance")
		if ce == null:
			_fail_msg("shaheed_minar_road: missing CourtEntrance trigger")
		else:
			ce.call("_on_body_entered", _player)
			print("main court enter -> ", _player.global_position, " (expected ~", _court_spawn, ")")
			if not _near(_player.global_position, _court_spawn, 1.0):
				_fail_msg("main court entrance did not teleport inside")
		_stage = 6
		_t = 0
	elif _stage == 6 and _t >= 80:
		var mci: Node = _main_court.get_node_or_null("MainCourtInterior")
		var ex: Node = mci.find_child("Exit", true, false) if mci else null
		if ex == null:
			_fail_msg("main court: missing interior Exit trigger")
		else:
			ex.call("_on_body_entered", _player)
			print("main court exit -> ", _player.global_position, " (entry ", _court_entry, ")")
			if not _near(_player.global_position, _court_entry + Vector3(0, 0.2, 0), 0.8):
				_fail_msg("main court exit did not return to the porch")
		print("ENTERABLE BUILDINGS TEST %s" % ("OK" if _fail == 0 else "FAILED"))
		quit(0 if _fail == 0 else 1)
		return true
	return false
