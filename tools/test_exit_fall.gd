extends SceneTree
## Regression test: leaving the Judge Court must drop the player safely outside
## and must NOT bounce back into the interior (return position was inside the
## entrance trigger, re-firing it -> endless falling/looping).
## Run: godot --headless --path . --script tools/test_exit_fall.gd

var _fail := 0
var _t := 0
var _stage := 0
var _player: Node3D
var _scene: Node
var _entered_once := false
var _teleports_in := 0
var _prev_y := 0.0


func _fail_msg(m: String) -> void:
	print("FAIL: ", m)
	_fail += 1


func _physics_process(_d: float) -> bool:
	_t += 1
	if _stage == 0 and _t >= 2:
		_scene = load("res://scenes/environment/landmarks/judge_court.tscn").instantiate()
		root.add_child(_scene)
		_player = load("res://scenes/player/player.tscn").instantiate()
		root.add_child(_player)
		# Stand in the porch entrance trigger (world space of the court at origin).
		_player.global_position = Vector3(0, 0.9, 7.6)
		_stage = 1
		_t = 0
	elif _stage == 1 and _t >= 12:
		print("after entering: ", _player.global_position)
		if _player.global_position.y > -80.0:
			_fail_msg("player did not enter the court interior")
		# Walk into the interior exit trigger.
		var interior: Node3D = _scene.get_node("Interior")
		_player.global_position = interior.global_position + Vector3(0, 0.8, 7.8)
		_stage = 2
		_t = 0
	elif _stage == 2 and _t >= 12:
		print("after exit: ", _player.global_position)
		if _player.global_position.y < -1.0:
			_fail_msg("player did not return outside on exit")
		_prev_y = _player.global_position.y
		_stage = 3
		_t = 0
	elif _stage == 3:
		# Watch for 2 seconds: the player must stay outside on solid ground.
		if _player.global_position.y < -5.0:
			_teleports_in += 1
			_player.global_position = Vector3(0, 0.9, 7.6)
		if _t >= 120:
			print("final position: ", _player.global_position, " (fall loops: ", _teleports_in, ")")
			if _teleports_in > 0:
				_fail_msg("player was teleported back inside after exiting (%d times)" % _teleports_in)
			if _player.global_position.y < -0.5:
				_fail_msg("player is falling after exit (y=%.2f)" % _player.global_position.y)
			print("EXIT FALL TEST %s" % ("OK" if _fail == 0 else "FAILED"))
			quit(0 if _fail == 0 else 1)
			return true
	return false
