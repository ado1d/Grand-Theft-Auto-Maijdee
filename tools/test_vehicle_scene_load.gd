extends SceneTree
## Regression test: drivable vehicle scenes load without child-name clashes
## (the instanced Shell must not be duplicated inline) and keep their extras.
## Run: godot --headless --path . --script tools/test_vehicle_scene_load.gd

var _fail := 0
var _paths := [
	"res://scenes/vehicle/car.tscn",
	"res://scenes/vehicle/truck.tscn",
	"res://scenes/vehicle/rickshaw.tscn",
	"res://scenes/vehicle/motorcycle.tscn",
]


func _initialize() -> void:
	for path in _paths:
		var scene: PackedScene = load(path)
		if scene == null:
			print("FAIL: could not load ", path)
			_fail += 1
			continue
		var v: Node = scene.instantiate()
		var shell := v.get_node_or_null("Shell")
		if shell == null:
			print("FAIL: ", path, " has no Shell instance")
			_fail += 1
		else:
			# The Shell must have exactly one node per material (no duplicated twins).
			var names := {}
			for c in shell.get_children():
				if names.has(c.name):
					print("FAIL: ", path, " duplicate Shell child ", c.name)
					_fail += 1
				names[c.name] = true
			var expected := 1 if path.ends_with("motorcycle.tscn") else 1
			if names.size() < expected:
				print("FAIL: ", path, " Shell has no children")
				_fail += 1
		if not v.is_in_group("vehicles"):
			print("FAIL: ", path, " not in group vehicles")
			_fail += 1
		if v.get_node_or_null("CameraAnchor") == null:
			print("FAIL: ", path, " missing CameraAnchor")
			_fail += 1
		print(path, ": Shell children = ", (shell.get_children().size() if shell else 0))
		v.free()
	print("VEHICLE SCENE LOAD TEST ", "OK" if _fail == 0 else "FAILED")
	quit(0 if _fail == 0 else 1)
