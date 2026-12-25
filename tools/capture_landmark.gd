extends SceneTree
## Renders the Shaheed Minar Road landmark from fixed cameras and saves PNGs.
## Run: godot --path . --script tools/capture_landmark.gd -- --out=.shots

const SHOTS := [
	{"name": "front_left", "pos": Vector3(-16, 3.6, 14), "look": Vector3(-6, 6.0, -19), "fov": 52},
	{"name": "front_right", "pos": Vector3(18, 4.4, 16), "look": Vector3(4, 6.5, -19), "fov": 52},
	{"name": "close_detail", "pos": Vector3(-2, 2.2, 2), "look": Vector3(-6, 6.0, -19), "fov": 55},
	{"name": "street_corner", "pos": Vector3(-26, 2.0, 6), "look": Vector3(0, 7.0, -19), "fov": 48},
	{"name": "reference_angle", "pos": Vector3(-36, 1.9, 13), "look": Vector3(-4, 8.0, -22), "fov": 62},
	{"name": "porch_center", "pos": Vector3(0, 2.2, 16), "look": Vector3(0, 4.2, -19), "fov": 55},
	{"name": "east_stairs", "pos": Vector3(46, 7.0, 16), "look": Vector3(31, 8.0, -20), "fov": 55},
	{"name": "fence_gap_car", "pos": Vector3(-2, 2.2, 10), "look": Vector3(8, 3.0, -20), "fov": 58},
	{"name": "reference_angle2", "pos": Vector3(36, 1.8, 14), "look": Vector3(6, 8.5, -22), "fov": 60},
	{"name": "truck_close", "pos": Vector3(-4.5, 2.3, 9.5), "look": Vector3(-10, 1.6, 1.6), "fov": 45},
	{"name": "rickshaw_close", "pos": Vector3(4, 1.8, 8.5), "look": Vector3(2, 0.9, 3.4), "fov": 45},
]

var _frame := 0
var _shot_index := 0
var _cam: Camera3D
var _out_dir := "res://.shots"
var _started := false


func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			_out_dir = arg.substr(6)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(_out_dir))
	_build_scene()


func _build_scene() -> void:
	var env_scene: Node = load("res://scenes/environment/world_environment.tscn").instantiate()
	root.add_child(env_scene)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-38, 138, 0)
	sun.light_color = Color(1.0, 0.95, 0.86)
	sun.light_energy = 1.5
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 200.0
	root.add_child(sun)

	var scene: Node = load("res://scenes/environment/landmarks/shaheed_minar_road.tscn").instantiate()
	root.add_child(scene)

	_cam = Camera3D.new()
	_cam.near = 0.05
	_cam.far = 500.0
	root.add_child(_cam)
	_cam.current = true
	_apply_shot()
	_started = true


func _apply_shot() -> void:
	var s: Dictionary = SHOTS[_shot_index]
	_cam.fov = s["fov"]
	_cam.look_at_from_position(s["pos"], s["look"], Vector3.UP)


func _process(_delta: float) -> bool:
	if not _started:
		return false
	_frame += 1
	if _frame < 24:
		return false
	var img: Image = root.get_texture().get_image()
	var path := "%s/%s.png" % [_out_dir, SHOTS[_shot_index]["name"]]
	img.save_png(path)
	print("saved ", path)
	_shot_index += 1
	if _shot_index >= SHOTS.size():
		return true
	_frame = 0
	_apply_shot()
	return false
