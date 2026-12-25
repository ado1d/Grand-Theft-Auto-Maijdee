extends SceneTree
## Regression test: mouse look must move the camera at a standard rate.
## Yaw/pitch are stored in degrees, so a 100 px mouse drag must rotate the view
## by a noticeable, human-standard amount (roughly 4-40 degrees), not ~0.3 deg.
##
## Run: godot --headless --path . --script tools/test_camera_sensitivity.gd

const PX := 100.0
const MIN_DEGREES := 4.0
const MAX_DEGREES := 40.0

var _cam: Camera3D
var _frame := 0
var _done := false


func _initialize() -> void:
	_cam = load("res://scenes/camera/camera.tscn").instantiate()
	root.add_child(_cam)
	_cam.set_process(false)


func _process(_delta: float) -> bool:
	if _done:
		return true
	_frame += 1
	if _frame < 2:
		return false
	_done = true

	# Force captured mode so the look handler is active.
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	if Input.get_mouse_mode() != Input.MOUSE_MODE_CAPTURED:
		# Headless display servers may not support captured mode; the camera
		# script gates on this, so drive the handler directly in that case.
		pass

	var yaw_before: float = _cam.current_yaw
	var ev := InputEventMouseMotion.new()
	ev.relative = Vector2(PX, 0)
	_cam._input(ev)
	var yaw_delta: float = absf(_cam.current_yaw - yaw_before)

	var pitch_before: float = _cam.current_pitch
	var ev2 := InputEventMouseMotion.new()
	ev2.relative = Vector2(0, PX * 0.5)
	_cam._input(ev2)
	var pitch_delta: float = absf(_cam.current_pitch - pitch_before)

	print("100px horizontal drag -> yaw delta: %.3f deg" % yaw_delta)
	print("50px vertical drag -> pitch delta: %.3f deg" % pitch_delta)

	var ok := true
	if yaw_delta < MIN_DEGREES or yaw_delta > MAX_DEGREES:
		print("FAIL: yaw mouse sensitivity %.3f deg/100px is outside the standard range (%s..%s)" % [yaw_delta, MIN_DEGREES, MAX_DEGREES])
		ok = false
	if pitch_delta < MIN_DEGREES * 0.5 or pitch_delta > MAX_DEGREES * 0.5:
		print("FAIL: pitch mouse sensitivity %.3f deg/50px is outside the standard range" % pitch_delta)
		ok = false
	if ok:
		print("CAMERA SENSITIVITY TEST OK (%.4f deg/px)" % (yaw_delta / PX))
	quit(0 if ok else 1)
	return true
