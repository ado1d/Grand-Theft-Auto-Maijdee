extends SceneTree
## Renders interior views of the Judge Court and the 4 house interiors.
## Run: godot --path . --script tools/capture_interiors.gd -- --out=.shots

const SHOTS := [
	["court_hall", "res://scenes/environment/landmarks/judge_court.tscn", Vector3(0, -88.3, 6.8), Vector3(0, -88.6, -2)],
	["court_room", "res://scenes/environment/landmarks/judge_court.tscn", Vector3(-0.8, -88.2, -1.8), Vector3(-6, -88.8, -7)],
	["court_chamber", "res://scenes/environment/landmarks/judge_court.tscn", Vector3(2.6, -88.3, -2.0), Vector3(9, -88.8, -5.6)],
	["court_balcony", "res://scenes/environment/landmarks/judge_court.tscn", Vector3(-5.6, -87.4, 1.2), Vector3(-8.6, -88.2, -0.6)],
	["house_a", "res://scenes/interiors/house_interior_a.tscn", Vector3(1.5, 1.7, 2.6), Vector3(-2.2, 1.3, 0.2)],
	["house_b", "res://scenes/interiors/house_interior_b.tscn", Vector3(1.5, 1.7, 3.1), Vector3(-2.0, 1.1, -1.0)],
	["house_c", "res://scenes/interiors/house_interior_c.tscn", Vector3(1.5, 1.7, 2.6), Vector3(-1.4, 1.1, -0.8)],
	["house_d", "res://scenes/interiors/house_interior_d.tscn", Vector3(1.5, 1.7, 3.1), Vector3(-2.2, 1.1, -0.8)],
	["main_court_hall", "res://scenes/interiors/main_court_interior.tscn", Vector3(0, 1.7, 4.2), Vector3(-5, 1.4, -2)],
	["main_court_signs", "res://scenes/interiors/main_court_interior.tscn", Vector3(-2.0, 1.7, 4.2), Vector3(-1.0, 2.9, 1.8)],
	["main_court_door_sign", "res://scenes/interiors/main_court_interior.tscn", Vector3(-15.5, 1.7, 3.6), Vector3(-15.5, 3.0, 1.8)],
	["main_court_corridor", "res://scenes/interiors/main_court_interior.tscn", Vector3(10, 1.7, 3.15), Vector3(-15, 1.5, 3.15)],
	["main_court_room1", "res://scenes/interiors/main_court_interior.tscn", Vector3(-15.2, 1.7, 1.0), Vector3(-16.2, 1.3, -4.5)],
	["main_court_room1_world", "res://scenes/environment/landmarks/shaheed_minar_road.tscn", Vector3(-10.0, 1.7, -23.2), Vector3(-19.0, 1.2, -26.2)],
	["main_court_stairs", "res://scenes/interiors/main_court_interior.tscn", Vector3(-21.5, 1.8, 3.2), Vector3(-27.5, 1.5, -1.5)],
	["main_court_floor3_room", "res://scenes/environment/landmarks/shaheed_minar_road.tscn", Vector3(-15.2, 9.3, -21.5), Vector3(-16.2, 9.0, -27.0)],
	["main_court_balcony", "res://scenes/environment/landmarks/shaheed_minar_road.tscn", Vector3(1.6, 5.4, -19.2), Vector3(1.6, 4.5, 0.0)],
	["main_court_upper", "res://scenes/environment/landmarks/shaheed_minar_road.tscn", Vector3(6.0, 9.4, -19.3), Vector3(-10.0, 8.4, -20.5)],
	["main_court_top", "res://scenes/environment/landmarks/shaheed_minar_road.tscn", Vector3(1.6, 13.0, -19.2), Vector3(1.6, 12.1, 0.0)],
]

var _idx := 0
var _frame := 0
var _root_node: Node = null
var _cam: Camera3D
var _out := "res://.shots"


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			_out = a.substr(6)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(_out))
	var env: Node = load("res://scenes/environment/world_environment.tscn").instantiate()
	root.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-40, 140, 0)
	sun.light_energy = 0.6
	root.add_child(sun)
	_cam = Camera3D.new()
	_cam.fov = 70
	_cam.near = 0.05
	_cam.far = 400.0
	root.add_child(_cam)
	_cam.current = true


func _load_shot(i: int) -> void:
	if _root_node:
		_root_node.queue_free()
		_root_node = null
	var s: Array = SHOTS[i]
	_root_node = load(s[1]).instantiate()
	root.add_child(_root_node)
	_cam.look_at_from_position(s[2], s[3], Vector3.UP)


func _process(_d: float) -> bool:
	if _idx >= SHOTS.size():
		return true
	_frame += 1
	if _frame == 1:
		_load_shot(_idx)
	if _frame >= 25:
		root.get_texture().get_image().save_png("%s/%s.png" % [_out, SHOTS[_idx][0]])
		print("saved ", SHOTS[_idx][0])
		_idx += 1
		_frame = 0
	return false
