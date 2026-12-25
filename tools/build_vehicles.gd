extends SceneTree
## Bakes realistic static vehicle models into res://scenes/vehicle/:
##   car_body.tscn  - white sedan (used by the drivable car and the parked car)
##   truck.tscn     - covered cargo truck
##   rickshaw.tscn  - CNG auto-rickshaw
##
## Geometry is merged per material; wheels are CylinderMesh nodes so they can be
## swapped out or animated later.
##
## Run: godot --headless --path . --script tools/build_vehicles.gd

var mats := {}
var _st := {}
var _root: Node3D
var _prefix := ""


func _initialize() -> void:
	for key in ["paint_white", "paint_blue", "paint_green", "glass", "tire", "chrome", "dark", "head", "tail", "tarp"]:
		mats[key] = _mat_for(key)
	_build_car("res://scenes/vehicle/car_body.tscn")
	_build_truck("res://scenes/vehicle/truck.tscn")
	_build_rickshaw("res://scenes/vehicle/rickshaw.tscn")
	quit(0)


func _mat_for(key: String) -> Material:
	match key:
		"paint_white": return load("res://assets/materials/car_paint_white.tres")
		"paint_blue": return load("res://assets/materials/car_paint_blue.tres")
		"paint_green": return load("res://assets/materials/car_paint_green.tres")
		"glass": return load("res://assets/materials/window_dark.tres")
		"tire": return load("res://assets/materials/tire.tres")
		"chrome": return load("res://assets/materials/chrome.tres")
		"dark": return load("res://assets/materials/chassis_dark.tres")
		"head": return load("res://assets/materials/headlight.tres")
		"tail": return load("res://assets/materials/taillight.tres")
		"tarp": return load("res://assets/materials/cargo_tarp.tres")
	return null


# ------------------------------------------------------------ geometry

func _start(name: String) -> void:
	_root = Node3D.new()
	_root.name = name
	_st.clear()


func _s(key: String) -> SurfaceTool:
	if not _st.has(key):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		_st[key] = st
	return _st[key]


func _uv(p: Vector3, n: Vector3) -> Vector2:
	if absf(n.z) > 0.5:
		return Vector2(p.x, -p.y)
	if absf(n.x) > 0.5:
		return Vector2(p.z, -p.y)
	return Vector2(p.x, p.z)


func _quad(st: SurfaceTool, p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, n: Vector3) -> void:
	for p in [p0, p1, p2, p0, p2, p3]:
		st.set_normal(n)
		st.set_uv(_uv(p, n))
		st.add_vertex(p)


func _box(key: String, c: Vector3, s: Vector3) -> void:
	var st := _s(key)
	var h := s * 0.5
	_quad(st, Vector3(c.x - h.x, c.y - h.y, c.z + h.z), Vector3(c.x + h.x, c.y - h.y, c.z + h.z),
		Vector3(c.x + h.x, c.y + h.y, c.z + h.z), Vector3(c.x - h.x, c.y + h.y, c.z + h.z), Vector3(0, 0, 1))
	_quad(st, Vector3(c.x + h.x, c.y - h.y, c.z - h.z), Vector3(c.x - h.x, c.y - h.y, c.z - h.z),
		Vector3(c.x - h.x, c.y + h.y, c.z - h.z), Vector3(c.x + h.x, c.y + h.y, c.z - h.z), Vector3(0, 0, -1))
	_quad(st, Vector3(c.x + h.x, c.y - h.y, c.z + h.z), Vector3(c.x + h.x, c.y - h.y, c.z - h.z),
		Vector3(c.x + h.x, c.y + h.y, c.z - h.z), Vector3(c.x + h.x, c.y + h.y, c.z + h.z), Vector3(1, 0, 0))
	_quad(st, Vector3(c.x - h.x, c.y - h.y, c.z - h.z), Vector3(c.x - h.x, c.y - h.y, c.z + h.z),
		Vector3(c.x - h.x, c.y + h.y, c.z + h.z), Vector3(c.x - h.x, c.y + h.y, c.z - h.z), Vector3(-1, 0, 0))
	_quad(st, Vector3(c.x - h.x, c.y + h.y, c.z + h.z), Vector3(c.x + h.x, c.y + h.y, c.z + h.z),
		Vector3(c.x + h.x, c.y + h.y, c.z - h.z), Vector3(c.x - h.x, c.y + h.y, c.z - h.z), Vector3(0, 1, 0))
	_quad(st, Vector3(c.x - h.x, c.y - h.y, c.z - h.z), Vector3(c.x + h.x, c.y - h.y, c.z - h.z),
		Vector3(c.x + h.x, c.y - h.y, c.z + h.z), Vector3(c.x - h.x, c.y - h.y, c.z + h.z), Vector3(0, -1, 0))


func _wheel(name: String, pos: Vector3, radius: float, width: float, hub_radius: float) -> void:
	var tire := MeshInstance3D.new()
	tire.name = name
	var tm := CylinderMesh.new()
	tm.top_radius = radius
	tm.bottom_radius = radius
	tm.height = width
	tm.radial_segments = 18
	tm.rings = 1
	tire.mesh = tm
	tire.material_override = mats["tire"]
	tire.position = pos
	tire.rotation = Vector3(0, 0, PI * 0.5)  # axis along X
	_root.add_child(tire)

	var hub := MeshInstance3D.new()
	hub.name = name + "Hub"
	var hm := CylinderMesh.new()
	hm.top_radius = hub_radius
	hm.bottom_radius = hub_radius
	hm.height = width + 0.03
	hm.radial_segments = 14
	hm.rings = 1
	hub.mesh = hm
	hub.material_override = mats["chrome"]
	hub.position = pos
	hub.rotation = Vector3(0, 0, PI * 0.5)
	_root.add_child(hub)


func _commit_meshes() -> void:
	for key in _st.keys():
		var mesh: ArrayMesh = _st[key].commit()
		if mesh == null:
			continue
		var mi := MeshInstance3D.new()
		mi.name = key.capitalize().replace("_", "")
		mi.mesh = mesh
		mi.material_override = mats[key]
		_root.add_child(mi)


func _save(path: String) -> void:
	_assign_owner(_root, _root)
	var packed := PackedScene.new()
	var err := packed.pack(_root)
	if err == OK:
		err = ResourceSaver.save(packed, path)
	if err != OK:
		push_error("failed to save %s (%s)" % [path, err])
	else:
		print("saved ", path)


func _assign_owner(node: Node, owner: Node) -> void:
	for c in node.get_children():
		c.owner = owner
		_assign_owner(c, owner)


# ------------------------------------------------------------ car (+Z is front)

func _build_car(path: String) -> void:
	_start("CarBody")
	# Lower body, hood and trunk (white paint).
	_box("paint_white", Vector3(0, 0.66, 0.0), Vector3(1.76, 0.52, 4.15))
	_box("paint_white", Vector3(0, 0.96, 1.45), Vector3(1.66, 0.16, 1.2))
	_box("paint_white", Vector3(0, 0.97, -1.7), Vector3(1.64, 0.14, 0.7))
	# Cabin shell.
	_box("paint_white", Vector3(0, 1.22, -0.18), Vector3(1.58, 0.54, 2.15))
	_box("paint_white", Vector3(0, 1.5, -0.2), Vector3(1.5, 0.08, 1.9))
	# Windows.
	_box("glass", Vector3(0, 1.25, 0.9), Vector3(1.42, 0.4, 0.04))
	_box("glass", Vector3(0, 1.25, -1.26), Vector3(1.42, 0.38, 0.04))
	for side in [-1.0, 1.0]:
		_box("glass", Vector3(side * 0.8, 1.25, -0.18), Vector3(0.04, 0.38, 1.86))
		_box("paint_white", Vector3(side * 0.8, 1.25, -0.18), Vector3(0.06, 0.42, 0.1))
	# Pillars.
	for z in [0.82, -1.18]:
		for side in [-1.0, 1.0]:
			_box("paint_white", Vector3(side * 0.77, 1.25, z), Vector3(0.11, 0.46, 0.12))
	# Bumpers, grille, plates.
	_box("dark", Vector3(0, 0.5, 2.08), Vector3(1.8, 0.2, 0.22))
	_box("dark", Vector3(0, 0.5, -2.08), Vector3(1.8, 0.2, 0.22))
	_box("dark", Vector3(0, 0.78, 2.085), Vector3(0.72, 0.16, 0.05))
	_box("chrome", Vector3(0, 0.6, 2.1), Vector3(1.0, 0.04, 0.04))
	_box("chrome", Vector3(0, 0.62, -2.1), Vector3(0.5, 0.14, 0.03))
	# Lights.
	for side in [-1.0, 1.0]:
		_box("head", Vector3(side * 0.62, 0.8, 2.07), Vector3(0.34, 0.14, 0.06))
		_box("tail", Vector3(side * 0.62, 0.82, -2.075), Vector3(0.36, 0.14, 0.06))
		_box("paint_white", Vector3(side * 0.94, 1.16, 0.72), Vector3(0.14, 0.09, 0.2))
		# Wheel arch shadows.
		_box("dark", Vector3(side * 0.89, 0.6, 1.3), Vector3(0.06, 0.34, 0.92))
		_box("dark", Vector3(side * 0.89, 0.6, -1.3), Vector3(0.06, 0.34, 0.92))
	# Wheels (axis X).
	for side in [-1.0, 1.0]:
		_wheel("TireF" + ("L" if side < 0 else "R"), Vector3(side * 0.86, 0.35, 1.3), 0.35, 0.22, 0.2)
		_wheel("TireR" + ("L" if side < 0 else "R"), Vector3(side * 0.86, 0.35, -1.3), 0.35, 0.22, 0.2)
	_commit_meshes()
	_save(path)


# ------------------------------------------------------- truck (front is -X)

func _build_truck(path: String) -> void:
	_start("Truck")
	# Chassis.
	_box("dark", Vector3(0, 0.64, 0), Vector3(6.9, 0.24, 2.0))
	# Cargo box with tarp roof.
	_box("tarp", Vector3(0.95, 1.95, 0), Vector3(4.4, 2.3, 2.45))
	_box("tarp", Vector3(0.95, 3.14, 0), Vector3(4.55, 0.12, 2.55))
	_box("dark", Vector3(0.95, 0.86, 0), Vector3(4.5, 0.12, 2.5))
	# Cargo side ribs and rear door frame.
	for zside in [-1.235, 1.235]:
		for rx in [-0.9, -0.1, 0.7, 1.5, 2.3, 3.0]:
			_box("dark", Vector3(rx, 1.95, zside), Vector3(0.07, 2.2, 0.04))
	_box("dark", Vector3(3.17, 1.95, 0), Vector3(0.05, 2.2, 0.08))
	_box("dark", Vector3(3.17, 1.95, 0.95), Vector3(0.05, 2.2, 0.06))
	_box("dark", Vector3(3.17, 1.95, -0.95), Vector3(0.05, 2.2, 0.06))
	# Cab.
	_box("paint_blue", Vector3(-2.45, 1.62, 0), Vector3(2.3, 1.86, 2.3))
	_box("paint_blue", Vector3(-2.45, 2.58, 0), Vector3(2.2, 0.08, 2.2))
	# Glass.
	_box("glass", Vector3(-3.62, 1.98, 0), Vector3(0.05, 0.72, 1.94))
	for side in [-1.0, 1.0]:
		_box("glass", Vector3(-2.3, 1.96, side * 1.16), Vector3(0.95, 0.6, 0.05))
	# Grille, bumper, lights.
	_box("dark", Vector3(-3.63, 1.1, 0), Vector3(0.05, 0.5, 1.5))
	_box("chrome", Vector3(-3.68, 0.72, 0), Vector3(0.16, 0.28, 2.45))
	_box("chrome", Vector3(3.2, 0.7, 0), Vector3(0.12, 0.22, 2.3))
	for side in [-1.0, 1.0]:
		_box("head", Vector3(-3.63, 1.2, side * 0.86), Vector3(0.06, 0.22, 0.32))
		_box("tail", Vector3(3.17, 1.0, side * 0.86), Vector3(0.06, 0.18, 0.3))
		# Mud flaps.
		_box("dark", Vector3(2.95, 0.62, side * 1.15), Vector3(0.06, 0.6, 0.42))
	# Six wheels: front axle + rear tandem.
	for side in [-1.0, 1.0]:
		_wheel("TireF" + ("L" if side < 0 else "R"), Vector3(-2.6, 0.52, side * 1.2), 0.52, 0.3, 0.28)
		_wheel("TireML" + ("L" if side < 0 else "R"), Vector3(1.45, 0.52, side * 1.2), 0.52, 0.32, 0.28)
		_wheel("TireRL" + ("L" if side < 0 else "R"), Vector3(2.55, 0.52, side * 1.2), 0.52, 0.32, 0.28)
	_commit_meshes()
	_save(path)


# -------------------------------------------------- CNG rickshaw (front +X)

func _build_rickshaw(path: String) -> void:
	_start("Rickshaw")
	# Lower dark body and floor.
	_box("dark", Vector3(0.05, 0.62, 0), Vector3(1.95, 0.52, 1.3))
	_box("dark", Vector3(0.05, 0.34, 0), Vector3(1.7, 0.1, 1.15))
	# Green hood / fenders and roof.
	_box("paint_green", Vector3(0.62, 0.94, 0), Vector3(0.62, 0.2, 1.3))
	_box("paint_green", Vector3(-0.05, 1.8, 0), Vector3(1.9, 0.1, 1.32))
	_box("paint_green", Vector3(0.62, 1.66, 0), Vector3(0.5, 0.24, 1.3))
	_box("paint_green", Vector3(0.86, 1.48, 0), Vector3(0.1, 0.42, 1.28))
	# Corner pillars.
	for px in [0.55, -0.82]:
		for side in [-1.0, 1.0]:
			_box("paint_green", Vector3(px, 1.3, side * 0.6), Vector3(0.1, 0.86, 0.1))
	# Rear panel and windshield.
	_box("dark", Vector3(-0.88, 1.0, 0), Vector3(0.12, 1.0, 1.26))
	_box("glass", Vector3(0.76, 1.36, 0), Vector3(0.04, 0.66, 1.02))
	# Seats.
	_box("dark", Vector3(-0.45, 0.86, 0), Vector3(0.5, 0.14, 1.08))
	_box("dark", Vector3(-0.76, 1.18, 0), Vector3(0.12, 0.52, 1.08))
	_box("dark", Vector3(0.1, 0.86, 0), Vector3(0.42, 0.14, 1.06))
	# Headlight, taillights, handlebar.
	_box("head", Vector3(0.96, 0.86, 0), Vector3(0.06, 0.16, 0.22))
	_box("tail", Vector3(-0.95, 0.84, 0), Vector3(0.05, 0.12, 0.3))
	_box("chrome", Vector3(0.55, 1.04, 0), Vector3(0.06, 0.4, 0.62))
	# Wheels: 1 front, 2 rear.
	_wheel("TireF", Vector3(0.78, 0.27, 0), 0.27, 0.14, 0.15)
	for side in [-1.0, 1.0]:
		_wheel("TireR" + ("L" if side < 0 else "R"), Vector3(-0.55, 0.29, side * 0.63), 0.29, 0.16, 0.16)
	_commit_meshes()
	_save(path)
