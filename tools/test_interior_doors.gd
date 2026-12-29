extends SceneTree
## Regression test: the player (capsule diameter 1.0 m) must be able to walk
## through every doorway of the Main Judge Court interior on every floor,
## even when not perfectly centred on the opening.
## Run: godot --headless --path . --script tools/test_interior_doors.gd

const FH := 3.8
const DOORS := [
	["Courtroom1", -15.5],
	["JudgeChamber", -4.0],
	["ClerkOffice", 4.0],
	["Records", 12.0],
	["Courtroom2", 23.75],
]
const OFFSET := 0.15
const MAX_FRAMES := 200

var _fail := 0
var _t := 0
var _stage := 0
var _player: CharacterBody3D
var _scene: Node
var _cases: Array = []
var _ci := 0
var _phase := 0
var _pt := 0
var _held := {}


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


func _reset(pos: Vector3) -> void:
	_player.global_position = pos
	_player.velocity = Vector3.ZERO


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
		for f in 4:
			for d in DOORS:
				_cases.append(["floor %d %s" % [f + 1, d[0]], float(f) * FH, float(d[1])])
		_ci = 0
		_phase = 0
		_stage = 1
		_t = 0
	elif _stage == 1:
		if _phase == 0:
			var c: Array = _cases[_ci]
			var y0: float = c[1]
			var cx: float = c[2]
			_reset(Vector3(cx + OFFSET, y0 + 0.25, 3.0))
			_key(KEY_W, false)
			_key(KEY_S, true)  # walk north (-Z) into the room
			_phase = 1
			_pt = 0
		elif _phase == 1:
			_pt += 1
			var c: Array = _cases[_ci]
			var y0: float = c[1]
			var p: Vector3 = _player.global_position
			if p.z < 0.6 and absf(p.y - y0) < 0.6:
				_key(KEY_S, false)
				_key(KEY_W, true)  # walk back out to the corridor
				_phase = 2
				_pt = 0
			elif _pt > MAX_FRAMES:
				_key(KEY_S, false)
				_fail_msg("%s: could not walk through the doorway (stuck at %s)" % [c[0], str(p)])
				_ci += 1
				_phase = 0
				if _ci >= _cases.size():
					_finish()
					return true
		elif _phase == 2:
			_pt += 1
			var c: Array = _cases[_ci]
			var p: Vector3 = _player.global_position
			if p.z > 2.6:
				_key(KEY_W, false)
				_ci += 1
				_phase = 0
				if _ci >= _cases.size():
					_finish()
					return true
			elif _pt > MAX_FRAMES:
				_key(KEY_W, false)
				_fail_msg("%s: could not walk back out to the corridor (stuck at %s)" % [c[0], str(p)])
				_ci += 1
				_phase = 0
				if _ci >= _cases.size():
					_finish()
					return true
	return false


func _finish() -> void:
	print("DOORS TEST %s (%d cases)" % ["OK" if _fail == 0 else "FAILED", _cases.size()])
	quit(0 if _fail == 0 else 1)
