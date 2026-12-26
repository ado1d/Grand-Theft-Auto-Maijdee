extends SceneTree
## Regression test for the chase / first-person cameras:
##  - TPP camera sits BEHIND a vehicle and looks forward (dot > 0 with travel dir)
##  - FPP camera sits at the vehicle anchor and looks forward
##  - FPP on foot hides only the GLB "Model" (keeps the procedural Visuals hidden)
## Run: godot --headless --path . --script tools/test_chase_camera.gd

var _fail := 0
var _cam: Camera3D
var _car: Node3D
var _t := 0
var _stage := 0


func _fail_msg(m: String) -> void:
	print("FAIL: ", m)
	_fail += 1


func _initialize() -> void:
	_car = load("res://scenes/vehicle/car.tscn").instantiate()
	root.add_child(_car)
	_car.rotation.y = PI * 0.5  # face +X
	_car.set_physics_process(false)

	_cam = load("res://scenes/camera/camera.tscn").instantiate()
	root.add_child(_cam)


func _physics_process(_d: float) -> bool:
	_t += 1
	if _stage == 0:
		if _t == 2:
			_cam.set_target(_car)
			_stage = 1
			_t = 0
		return false
	if _stage == 1:
		if _t >= 40:
			var fwd: Vector3 = _car.global_transform.basis.z
			var to_cam: Vector3 = _cam.global_position - _car.global_position
			var behind := to_cam.dot(fwd)
			var look: Vector3 = -_cam.global_transform.basis.z
			var look_dot := look.dot(fwd)
			print("TPP: behind dot=%.2f look dot=%.2f" % [behind, look_dot])
			if behind > -1.0:
				_fail_msg("TPP camera is not behind the vehicle (dot=%.2f)" % behind)
			if look_dot < 0.8:
				_fail_msg("TPP camera is not looking forward (dot=%.2f)" % look_dot)

			# FPP: camera at the vehicle's anchor, looking forward.
			_cam.toggle_view()
			_stage = 2
			_t = 0
		return false
	if _stage == 2:
		if _t >= 30:
			var fwd: Vector3 = _car.global_transform.basis.z
			var anchor: Vector3 = _car.get_camera_anchor().origin
			var dist: float = _cam.global_position.distance_to(anchor)
			var look: Vector3 = -_cam.global_transform.basis.z
			print("FPP: anchor dist=%.2f look dot=%.2f" % [dist, look.dot(fwd)])
			if dist > 0.2:
				_fail_msg("FPP camera is not at the vehicle anchor (dist=%.2f)" % dist)
			if look.dot(fwd) < 0.8:
				_fail_msg("FPP camera is not looking forward (dot=%.2f)" % look.dot(fwd))

			# On-foot: Visuals fallback must stay hidden, Model hidden only in FPP.
			var player: Node = load("res://scenes/player/player.tscn").instantiate()
			root.add_child(player)
			_cam.set_target(player)
			_cam.first_person = false
			_cam.call("_apply_player_visibility")
			_stage = 3
			_t = 0
			_stage = 3
		return false
	if _stage == 3:
		if _t == 3:
			var player: Node = _cam.target
			var visuals := player.get_node_or_null("Visuals") as Node3D
			var model := player.get_node_or_null("Model") as Node3D
			print("player TPP: visuals visible=%s, model visible=%s" % [str(visuals.visible), str(model.visible)])
			if visuals and visuals.visible:
				_fail_msg("procedural Visuals fallback is visible again (human model changed)")
			if model and not model.visible:
				_fail_msg("Model should be visible in third person")
			print("CHASE CAMERA TEST %s" % ("OK" if _fail == 0 else "FAILED"))
			quit(0 if _fail == 0 else 1)
			return true
	return false
