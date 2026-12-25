extends SceneTree
## Runs the real main scene and saves screenshots from the in-game camera.
## Run: godot --path . --script tools/capture_game.gd -- --out=.shots

var _frame := 0
var _out_dir := "res://.shots"
var _main: Node
var _stage := 0
var _stage_frames := 0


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


func _process(_delta: float) -> bool:
	_stage_frames += 1
	if _stage == 0:
		if _stage_frames >= 90:
			_snap("game_spawn")
			_stage = 1
			_stage_frames = 0
		return false
	if _stage == 1:
		# Walk the player out toward the road edge / mud and look at the building.
		var player := _main.get_node_or_null("Player") as Node3D
		if player:
			player.global_position = Vector3(120, 1.5, 26)
		if _stage_frames >= 60:
			_snap("game_mud_front")
			_stage = 2
			_stage_frames = 0
		return false
	if _stage == 2:
		var player := _main.get_node_or_null("Player") as Node3D
		if player:
			player.global_position = Vector3(150, 1.5, 12)
		if _stage_frames >= 60:
			_snap("game_east_end")
			return true
		return false
	return false
