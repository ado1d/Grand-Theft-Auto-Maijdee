extends SceneTree
## Runs the real main scene and saves screenshots from the in-game camera.
## Captures on-foot spawn, driving TPP, and first-person driving views.
## Run: godot --path . --script tools/capture_game.gd -- --out=.shots

var _out_dir := "res://.shots"
var _main: Node
var _stage := 0
var _stage_frames := 0
var _player: Node3D
var _camera: Node3D


func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			_out_dir = arg.substr(6)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(_out_dir))
	_main = load("res://scenes/main.tscn").instantiate()
	root.add_child(_main)


func _snap(name: String) -> void:
	var img: Image = root.get_texture().get_image()
	img.save_png("%s/%s.png" % [_out_dir, name])
	print("saved ", name)


func _teleport(pos: Vector3) -> void:
	if _player:
		_player.global_position = pos
		_player.velocity = Vector3.ZERO


func _process(_delta: float) -> bool:
	_stage_frames += 1
	if _player == null:
		_player = _main.get_node_or_null("Player") as Node3D
		_camera = _main.get_node_or_null("Camera3D") as Node3D
	if _stage == 0:
		if _stage_frames >= 90:
			_snap("game_spawn")
			_stage = 1
			_stage_frames = 0
		return false
	if _stage == 1:
		# Walk up to the drivable car and get in (TPP).
		if _stage_frames == 2:
			_teleport(Vector3(124.2, 1.2, 7.0))
		if _stage_frames == 8:
			_player.call("_enter_vehicle")
		if _stage_frames >= 70:
			_snap("game_drive_car_tpp")
			_stage = 2
			_stage_frames = 0
		return false
	if _stage == 2:
		# First-person view inside the car.
		if _stage_frames == 2:
			_camera.call("toggle_view")
		if _stage_frames >= 40:
			if _camera.has_method("get_camera_anchor"):
				pass
			var veh = _player.current_vehicle if _player and "current_vehicle" in _player else null
			print("DBG fpp cam pos=", _camera.global_position, " rot=", _camera.global_rotation_degrees, " veh=", veh)
			if veh:
				print("DBG anchor=", veh.get_camera_anchor().origin, " veh_pos=", veh.global_position, " veh_rot=", veh.global_rotation_degrees, " yaw=", _camera.get("current_yaw"), " pitch=", _camera.get("current_pitch"))
			_snap("game_drive_car_fpp")
			_stage = 3
			_stage_frames = 0
		return false
	if _stage == 3:
		if _stage_frames == 2:
			if _camera.get("first_person"):
				_camera.call("toggle_view")
			_player.call("_exit_vehicle")
			_teleport(Vector3(122.0, 1.2, 5.2))
		if _stage_frames == 10:
			_player.call("_enter_vehicle")
		if _stage_frames >= 60:
			_snap("game_drive_cng_tpp")
			_stage = 4
			_stage_frames = 0
		return false
	if _stage == 4:
		if _stage_frames == 2:
			_camera.call("toggle_view")
		if _stage_frames >= 40:
			_snap("game_drive_cng_fpp")
			_stage = 5
			_stage_frames = 0
		return false
	if _stage == 5:
		if _stage_frames == 2:
			_camera.call("toggle_view")
			_player.call("_exit_vehicle")
			_teleport(Vector3(120.0, 1.2, 8.0))
			_camera.call("toggle_view")  # first-person on foot
		if _stage_frames >= 40:
			_snap("game_onfoot_fpp")
			return true
		return false
	return false
