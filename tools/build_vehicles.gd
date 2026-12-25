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
	for key in ["paint_white", "paint_blue", "paint_green", "glass", "tire", "chrome", "dark", "head", "tail", "tarp", "truck_yellow", "cargo_white", "rim", "recess"]:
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
		"truck_yellow": return load("res://assets/materials/truck_yellow.tres")
		"cargo_white": return load("res://assets/materials/cargo_white.tres")
		"rim": return load("res://assets/materials/wheel_rim.tres")
		"recess": return load("res://assets/materials/veranda_shadow.tres")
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


func _wheel(name: String, pos: Vector3, radius: float, width: float, hub_radius: float, rim_key: String = "chrome", axis: String = "x") -> void:
	# axis = cylinder axle direction: "x" for vehicles driving along Z, "z" for those driving along X.
	var rot := Vector3(0, 0, PI * 0.5) if axis == "x" else Vector3(PI * 0.5, 0, 0)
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
	tire.rotation = rot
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
	hub.material_override = mats[rim_key]
	hub.position = pos
	hub.rotation = rot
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
	# Chassis rails and under-body dark parts.
	_box("dark", Vector3(0, 0.66, 0), Vector3(7.0, 0.22, 1.9))
	_box("dark", Vector3(-0.1, 0.78, 0), Vector3(5.4, 0.12, 2.05))
	# Fuel tank and exhaust on the left side.
	_box("chrome", Vector3(-0.6, 0.66, 1.02), Vector3(1.1, 0.46, 0.42))
	_box("dark", Vector3(3.35, 1.55, 1.12), Vector3(0.12, 1.7, 0.12))
	# ---------------- cargo box ----------------
	var cx := 1.15
	_box("cargo_white", Vector3(cx, 2.06, 0), Vector3(4.5, 2.16, 2.42))
	_box("tarp", Vector3(cx, 3.16, 0), Vector3(4.6, 0.1, 2.5))
	# Blue painted lower band of the tarp sides.
	for side in [-1.0, 1.0]:
		_box("paint_blue", Vector3(cx, 1.42, side * 1.215), Vector3(4.3, 0.86, 0.03))
	# Steel frame ribs on the sides.
	for side in [-1.0, 1.0]:
		for rx in [cx - 2.15, cx - 1.1, cx - 0.05, cx + 1.0, cx + 2.15]:
			_box("dark", Vector3(rx, 2.06, side * 1.235), Vector3(0.08, 2.16, 0.05))
	# Rear frame and dark open interior hint.
	_box("dark", Vector3(3.42, 2.06, 0), Vector3(0.06, 2.16, 0.08))
	_box("dark", Vector3(3.42, 2.06, 1.16), Vector3(0.06, 2.16, 0.1))
	_box("dark", Vector3(3.42, 2.06, -1.16), Vector3(0.06, 2.16, 0.1))
	_box("recess", Vector3(3.42, 2.06, 0), Vector3(0.05, 2.0, 2.15))
	# ---------------- cab (yellow) ----------------
	var cabx := -2.35
	_box("truck_yellow", Vector3(cabx, 1.78, 0), Vector3(2.2, 1.86, 2.26))
	# Roof and sun visor.
	_box("truck_yellow", Vector3(cabx, 2.74, 0), Vector3(2.2, 0.1, 2.3))
	_box("truck_yellow", Vector3(cabx - 1.22, 2.62, 0), Vector3(0.36, 0.1, 2.24))
	# White roof panel like the reference truck.
	_box("cargo_white", Vector3(cabx - 0.1, 2.81, 0), Vector3(1.7, 0.06, 1.9))
	# Windshield and side glass.
	_box("dark", Vector3(cabx - 1.12, 2.05, 0), Vector3(0.03, 0.84, 2.06))
	_box("glass", Vector3(cabx - 1.135, 2.05, 0), Vector3(0.02, 0.74, 1.96))
	for side in [-1.0, 1.0]:
		_box("dark", Vector3(cabx - 0.15, 2.04, side * 1.145), Vector3(1.05, 0.7, 0.03))
		_box("glass", Vector3(cabx - 0.15, 2.04, side * 1.16), Vector3(0.95, 0.6, 0.02))
		# Mirror arm and mirror.
		_box("dark", Vector3(cabx - 1.0, 2.15, side * 1.3), Vector3(0.06, 0.06, 0.24))
		_box("truck_yellow", Vector3(cabx - 1.02, 2.02, side * 1.42), Vector3(0.06, 0.32, 0.16))
	# Front grille (black with slats), bumper, lights.
	_box("dark", Vector3(cabx - 1.11, 1.22, 0), Vector3(0.06, 0.56, 1.7))
	for gy in [1.08, 1.22, 1.36]:
		_box("chrome", Vector3(cabx - 1.145, gy, 0), Vector3(0.02, 0.06, 1.3))
	_box("dark", Vector3(cabx - 1.16, 0.68, 0), Vector3(0.22, 0.26, 2.32))
	_box("chrome", Vector3(cabx - 1.17, 0.76, 0), Vector3(0.05, 0.06, 2.2))
	for side in [-1.0, 1.0]:
		# Headlights (warm white) and amber indicators.
		_box("head", Vector3(cabx - 1.135, 0.92, side * 0.78), Vector3(0.06, 0.2, 0.34))
		_box("tail", Vector3(cabx - 1.135, 0.92, side * 1.02), Vector3(0.06, 0.16, 0.16))
		# Taillights at the cargo rear.
		_box("tail", Vector3(3.44, 1.0, side * 0.9), Vector3(0.06, 0.18, 0.3))
		# Mudguards over front and rear wheels.
		_box("dark", Vector3(-2.55, 1.12, side * 1.16), Vector3(1.1, 0.08, 0.4))
		_box("dark", Vector3(1.95, 1.06, side * 1.16), Vector3(1.9, 0.08, 0.46))
		# Mud flaps.
		_box("dark", Vector3(2.86, 0.62, side * 1.1), Vector3(0.06, 0.62, 0.44))
	# Front plate.
	_box("cargo_white", Vector3(cabx - 1.275, 0.62, 0), Vector3(0.03, 0.2, 0.56))
	# Wheels: front single, rear dual pairs.
	for side in [-1.0, 1.0]:
		_wheel("TireF" + ("L" if side < 0 else "R"), Vector3(-2.55, 0.52, side * 1.02), 0.52, 0.3, 0.27, "rim", "z")
		_wheel("TireRout" + ("L" if side < 0 else "R"), Vector3(1.95, 0.52, side * 1.24), 0.52, 0.28, 0.26, "rim", "z")
		_wheel("TireRin" + ("L" if side < 0 else "R"), Vector3(1.95, 0.52, side * 0.94), 0.52, 0.28, 0.26, "rim", "z")
	_commit_meshes()
	_save(path)


# -------------------------------------------------- CNG rickshaw (front +X)

func _build_rickshaw(path: String) -> void:
	_start("Rickshaw")
	# Lower body (green with dark skirt).
	_box("paint_green", Vector3(0.05, 0.68, 0), Vector3(1.95, 0.5, 1.3))
	_box("dark", Vector3(0.05, 0.4, 0), Vector3(1.8, 0.16, 1.18))
	# Hood / front fairing.
	_box("paint_green", Vector3(0.7, 0.95, 0), Vector3(0.56, 0.2, 1.3))
	_box("paint_green", Vector3(0.94, 0.8, 0), Vector3(0.12, 0.5, 1.24))
	_box("dark", Vector3(0.98, 0.62, 0), Vector3(0.1, 0.24, 1.0))
	# Side lower panels (green) leaving the upper half open like a CNG.
	for side in [-1.0, 1.0]:
		_box("paint_green", Vector3(-0.25, 1.08, side * 0.62), Vector3(1.35, 0.3, 0.06))
		# Roof pillars.
		for px in [0.52, -0.8]:
			_box("paint_green", Vector3(px, 1.35, side * 0.6), Vector3(0.1, 0.88, 0.1))
	# Roof with rounded front brow.
	_box("paint_green", Vector3(-0.08, 1.8, 0), Vector3(1.86, 0.1, 1.32))
	_box("paint_green", Vector3(0.6, 1.67, 0), Vector3(0.52, 0.26, 1.3))
	_box("paint_green", Vector3(0.82, 1.52, 0), Vector3(0.14, 0.3, 1.26))
	# Rear panel and windshield.
	_box("paint_green", Vector3(-0.92, 1.0, 0), Vector3(0.14, 1.0, 1.28))
	_box("dark", Vector3(0.73, 1.36, 0), Vector3(0.04, 0.74, 1.1))
	_box("glass", Vector3(0.76, 1.36, 0), Vector3(0.05, 0.66, 1.02))
	# Interior: floor, seats, handlebar.
	_box("dark", Vector3(-0.05, 0.5, 0), Vector3(1.7, 0.06, 1.1))
	_box("dark", Vector3(-0.45, 0.9, 0), Vector3(0.5, 0.16, 1.06))
	_box("dark", Vector3(-0.77, 1.2, 0), Vector3(0.12, 0.5, 1.06))
	_box("dark", Vector3(0.1, 0.9, 0), Vector3(0.4, 0.16, 1.04))
	_box("chrome", Vector3(0.55, 1.06, 0), Vector3(0.06, 0.38, 0.6))
	# Front plate, headlight, indicators, taillights.
	_box("cargo_white", Vector3(1.0, 0.68, 0), Vector3(0.04, 0.16, 0.42))
	_box("head", Vector3(0.995, 0.92, 0), Vector3(0.05, 0.16, 0.24))
	for side in [-1.0, 1.0]:
		_box("tail", Vector3(0.99, 0.86, side * 0.48), Vector3(0.05, 0.1, 0.14))
		_box("tail", Vector3(-0.99, 0.86, side * 0.42), Vector3(0.05, 0.14, 0.26))
	# Wheels: 1 front, 2 rear (dark steel rims).
	_wheel("TireF", Vector3(0.8, 0.28, 0), 0.28, 0.15, 0.15, "rim", "z")
	for side in [-1.0, 1.0]:
		_wheel("TireR" + ("L" if side < 0 else "R"), Vector3(-0.55, 0.3, side * 0.64), 0.3, 0.16, 0.16, "rim", "z")
	_commit_meshes()
	_save(path)
