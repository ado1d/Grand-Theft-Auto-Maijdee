extends SceneTree
## Visual ground truth: drive the car forward, press A, capture the view.
## The landmark building is on the car's LEFT (north, -Z).

var _main: Node
var _player: Node3D
var _t := 0
var _car: Node3D


func _initialize() -> void:
	_main = load("res://scenes/main.tscn").instantiate()
	root.add_child(_main)


func _key(code: int, pressed: bool) -> void:
	var ev := InputEventKey.new()
	ev.physical_keycode = code
	ev.keycode = code
	ev.pressed = pressed
	Input.parse_input_event(ev)
	Input.flush_buffered_events()


func _snap(n: String) -> void:
	root.get_texture().get_image().save_png("res://.shots/%s.png" % n)
	print("saved ", n)


func _process(_d: float) -> bool:
	_t += 1
	if _player == null:
		_player = _main.get_node_or_null("Player") as Node3D
	if _t == 30:
		_player.global_position = Vector3(124.2, 1.2, 7.0)
	if _t == 40:
		_player.call("_enter_vehicle")
		_car = _player.current_vehicle
	if _t == 55:
		_key(KEY_W, true)
	if _t == 100:
		print("before A: rot_y=", _car.global_rotation_degrees.y, " steering=", _car.get("steering"), " vel=", _car.linear_velocity)
		_key(KEY_A, true)
	if _t == 150:
		_snap("probe_turn_left_A")
		print("A pressed: pos=", _car.global_position, " rot_y=", _car.global_rotation_degrees.y, " steering=", _car.get("steering"), " type=", _car.get("vehicle_type"), " name=", _car.name)
		return true
	return false
