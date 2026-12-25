extends SceneTree
## Captures the open world around the Shaheed Minar Road landmark so ground /
## building alignment can be checked against the reference view.
## Run: godot --path . --script tools/capture_world.gd -- --out=.shots

const SHOTS := [
	{"name": "world_landmark_front", "pos": Vector3(104, 1.9, 24), "look": Vector3(120, 6.0, -19), "fov": 60},
	{"name": "world_landmark_gap", "pos": Vector3(88, 1.6, 12), "look": Vector3(120, 3.0, -19), "fov": 60},
	{"name": "world_origin", "pos": Vector3(-2, 2.0, 16), "look": Vector3(4, 4.0, -30), "fov": 60},
	{"name": "world_landmark_back", "pos": Vector3(120, 3.0, 40), "look": Vector3(120, 4.0, -19), "fov": 60},
]

var _frame := 0
var _shot := 0
var _cam: Camera3D
var _out_dir := "res://.shots"
var _started := false


func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			_out_dir = arg.substr(6)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(_out_dir))
	var env_scene: Node = load("res://scenes/environment/world_environment.tscn").instantiate()
	root.add_child(env_scene)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-38, 138, 0)
	sun.light_color = Color(1.0, 0.95, 0.86)
	sun.light_energy = 1.5
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 200.0
	root.add_child(sun)

	# Main world floor (same as main.tscn).
	var floor_mesh := BoxMesh.new()
	floor_mesh.size = Vector3(400, 1, 400)
	var floor_mi := MeshInstance3D.new()
	floor_mi.mesh = floor_mesh
	floor_mi.material_override = load("res://assets/materials/mud.tres")
	floor_mi.position = Vector3(0, -0.55, 0)
	root.add_child(floor_mi)

	var world: Node = load("res://scenes/environment/zone/open_world.tscn").instantiate()
	root.add_child(world)

	_cam = Camera3D.new()
	_cam.near = 0.05
	_cam.far = 600.0
	root.add_child(_cam)
	_cam.current = true
	_apply()
	_started = true


func _apply() -> void:
	var s: Dictionary = SHOTS[_shot]
	_cam.fov = s["fov"]
	_cam.look_at_from_position(s["pos"], s["look"], Vector3.UP)


func _process(_delta: float) -> bool:
	if not _started:
		return false
	_frame += 1
	if _frame < 24:
		return false
	var img: Image = root.get_texture().get_image()
	img.save_png("%s/%s.png" % [_out_dir, SHOTS[_shot]["name"]])
	print("saved ", SHOTS[_shot]["name"])
	_shot += 1
	if _shot >= SHOTS.size():
		return true
	_frame = 0
	_apply()
	return false
