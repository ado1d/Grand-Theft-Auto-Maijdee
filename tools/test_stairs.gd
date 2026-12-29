extends SceneTree
## Regression test: the player must be able to walk up the Main Judge Court
## staircase to the first floor (vertical box steps have no walkable slope).
## Run: godot --headless --path . --script tools/test_stairs.gd

var _fail := 0
var _t := 0
var _stage := 0
var _player: CharacterBody3D
var _scene: Node
var _y0 := 0.0


func _fail_msg(m: String) -> void:
	print("FAIL: ", m)
	_fail += 1


func _key(code: int, pressed: bool) -> void:
	var ev := InputEventKey.new()
	ev.physical_keycode = code
	ev.keycode = code
	ev.pressed = pressed
	Input.parse_input_event(ev)
	Input.flush_buffered_events()


func _physics_process(_d: float) -> bool:
	_t += 1
	if _stage == 0 and _t >= 2:
		var main_stub := Node.new()
		main_stub.name = "Main"
		root.add_child(main_stub)
		var ih := InputHandler.new()
		ih.name = "InputHandler"
		main_stub.add_child(ih)
		_scene = load("res://scenes/interiors/main_court_interior.tscn").instantiate()
		root.add_child(_scene)
		_player = load("res://scenes/player/player.tscn").instantiate()
		root.add_child(_player)
		# Bottom of the staircase (x 25..30, z runs from 6.5 up to -1.5).
		_player.global_position = Vector3(27.5, 0.4, 7.1)
		_player.rotation.y = 0.0  # facing -Z (towards the stairs)
		_stage = 1
		_t = 0
	elif _stage == 1 and _t >= 10:
		_y0 = _player.global_position.y
		_key(KEY_S, true)
		_stage = 2
		_t = 0
	if _stage == 2 and _t >= 700:
		_key(KEY_S, false)
		var p: Vector3 = _player.global_position
		print("stairs walk: start y=%.2f -> end=%s" % [_y0, str(p)])
		if p.y < 4.15:
			_fail_msg("player could not climb to the first floor (y=%.2f)" % p.y)
		if p.z > -2.0:
			_fail_msg("player did not reach the top landing (z=%.2f)" % p.z)
		print("STAIRS TEST %s" % ("OK" if _fail == 0 else "FAILED"))
		quit(0 if _fail == 0 else 1)
		return true
	return false
