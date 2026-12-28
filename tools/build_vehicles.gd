extends SceneTree
## Bakes vehicle scenes into res://scenes/vehicle/:
##   car_body.tscn       - parked white car (static prop, baked wheels)
##   car_shell.tscn      - car body without wheels (for the drivable car)
##   truck_shell.tscn    - cargo truck body without wheels (front is -X)
##   cng_shell.tscn      - CNG auto-rickshaw body without wheels (front +Z)
##   motorcycle_shell.tscn
##   car.tscn / truck.tscn / rickshaw.tscn / motorcycle.tscn
##       - drivable VehicleBody3D roots with VehicleWheel3D + wheel visuals
##
## Run: godot --headless --path . --script tools/build_vehicles.gd

const WHEEL_SCRIPT := "res://scripts/vehicle_physics.gd"

var mats := {}
var _st := {}
var _root: Node3D


func _initialize() -> void:
	for key in ["paint_white", "paint_blue", "paint_green", "glass", "glass_clear", "tire", "chrome", "dark",
			"head", "tail", "tarp", "truck_yellow", "cargo_white", "rim", "recess"]:
		mats[key] = _mat_for(key)
	_build_car_body("res://scenes/vehicle/car_body.tscn")
	_build_car_shell("res://scenes/vehicle/car_shell.tscn")
	_build_truck_shell("res://scenes/vehicle/truck_shell.tscn")
	_build_cng_shell("res://scenes/vehicle/cng_shell.tscn")
	_build_motorcycle_shell("res://scenes/vehicle/motorcycle_shell.tscn")
	_build_drivables()
	quit(0)


func _mat_for(key: String) -> Material:
	match key:
		"paint_white": return load("res://assets/materials/car_paint_white.tres")
		"paint_blue": return load("res://assets/materials/car_paint_blue.tres")
		"paint_green": return load("res://assets/materials/car_paint_green.tres")
		"glass": return load("res://assets/materials/window_dark.tres")
		"glass_clear": return load("res://assets/materials/glass_clear.tres")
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


# ------------------------------------------------------------ geometry helpers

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


func _mesh_node(parent: Node, node_name: String, size: Vector3, pos: Vector3, rot: Vector3, mat_key: String) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = mesh
	mi.material_override = mats[mat_key]
	mi.position = pos
	mi.rotation = rot
	parent.add_child(mi)
	return mi


func _cyl_node(parent: Node, node_name: String, radius: float, height: float, pos: Vector3, rot: Vector3, mat_key: String) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 16
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = mesh
	mi.material_override = mats[mat_key]
	mi.position = pos
	mi.rotation = rot
	parent.add_child(mi)
	return mi


func _wheel_free(name: String, pos: Vector3, radius: float, width: float, hub_radius: float, rim_key: String = "chrome", axis: String = "x") -> void:
	# Baked wheel (for the parked car only).
	var rot := Vector3(0, 0, PI * 0.5) if axis == "x" else Vector3(PI * 0.5, 0, 0)
	var tire := _cyl_node(_root, name, radius, width, pos, rot, "tire")
	tire.name = name
	var hub := _cyl_node(_root, name + "Hub", hub_radius, width + 0.03, pos, rot, rim_key)
	hub.name = name + "Hub"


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


func _assign_owner(node: Node, owner: Node) -> void:
	for c in node.get_children():
		c.owner = owner
		# Instanced sub-scenes carry their own children; recursing into them
		# would serialize duplicates of the shell meshes into the parent scene
		# and trigger Godot "incoming node's name clashes" load errors.
		if c.scene_file_path != "":
			continue
		_assign_owner(c, owner)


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


# ------------------------------------------------------------ car (front +Z)

func _car_boxes() -> void:
	_box("paint_white", Vector3(0, 0.66, 0.0), Vector3(1.76, 0.52, 4.15))
	_box("paint_white", Vector3(0, 0.96, 1.45), Vector3(1.66, 0.16, 1.2))
	_box("paint_white", Vector3(0, 0.97, -1.7), Vector3(1.64, 0.14, 0.7))
	_box("paint_white", Vector3(0, 1.22, -0.18), Vector3(1.58, 0.54, 2.15))
	_box("paint_white", Vector3(0, 1.5, -0.2), Vector3(1.5, 0.08, 1.9))
	_box("glass_clear", Vector3(0, 1.25, 0.9), Vector3(1.42, 0.4, 0.04))
	_box("glass_clear", Vector3(0, 1.25, -1.26), Vector3(1.42, 0.38, 0.04))
	for side in [-1.0, 1.0]:
		_box("glass_clear", Vector3(side * 0.8, 1.25, -0.18), Vector3(0.04, 0.38, 1.86))
		_box("paint_white", Vector3(side * 0.8, 1.25, -0.18), Vector3(0.06, 0.42, 0.1))
	for z in [0.82, -1.18]:
		for side in [-1.0, 1.0]:
			_box("paint_white", Vector3(side * 0.77, 1.25, z), Vector3(0.11, 0.46, 0.12))
	_box("dark", Vector3(0, 0.5, 2.08), Vector3(1.8, 0.2, 0.22))
	_box("dark", Vector3(0, 0.5, -2.08), Vector3(1.8, 0.2, 0.22))
	_box("dark", Vector3(0, 0.78, 2.085), Vector3(0.72, 0.16, 0.05))
	_box("chrome", Vector3(0, 0.6, 2.1), Vector3(1.0, 0.04, 0.04))
	_box("chrome", Vector3(0, 0.62, -2.1), Vector3(0.5, 0.14, 0.03))
	for side in [-1.0, 1.0]:
		_box("head", Vector3(side * 0.62, 0.8, 2.07), Vector3(0.34, 0.14, 0.06))
		_box("tail", Vector3(side * 0.62, 0.82, -2.075), Vector3(0.36, 0.14, 0.06))
		_box("paint_white", Vector3(side * 0.94, 1.16, 0.72), Vector3(0.14, 0.09, 0.2))
		_box("dark", Vector3(side * 0.89, 0.6, 1.3), Vector3(0.06, 0.34, 0.92))
		_box("dark", Vector3(side * 0.89, 0.6, -1.3), Vector3(0.06, 0.34, 0.92))
	# Cabin interior for the first-person view: dashboard, steering wheel, seats.
	_box("dark", Vector3(0, 1.0, 0.72), Vector3(1.46, 0.2, 0.24))
	_box("dark", Vector3(-0.36, 0.95, 0.42), Vector3(0.5, 0.14, 0.5))
	_box("dark", Vector3(0.36, 0.95, 0.42), Vector3(0.5, 0.14, 0.5))
	_box("dark", Vector3(-0.36, 1.14, 0.18), Vector3(0.5, 0.42, 0.12))
	_box("dark", Vector3(0.36, 1.14, 0.18), Vector3(0.5, 0.42, 0.12))
	_box("dark", Vector3(0, 0.98, -0.75), Vector3(1.36, 0.16, 0.6))
	_box("dark", Vector3(0, 1.16, -1.02), Vector3(1.36, 0.42, 0.12))


func _build_car_body(path: String) -> void:
	_start("CarBody")
	_car_boxes()
	for side in [-1.0, 1.0]:
		_wheel_free("TireF" + ("L" if side < 0 else "R"), Vector3(side * 0.86, 0.35, 1.3), 0.35, 0.22, 0.2)
		_wheel_free("TireR" + ("L" if side < 0 else "R"), Vector3(side * 0.86, 0.35, -1.3), 0.35, 0.22, 0.2)
	_commit_meshes()
	_save(path)


func _build_car_shell(path: String) -> void:
	_start("CarShell")
	_car_boxes()
	_commit_meshes()
	_save(path)


# ------------------------------------------------------- truck shell (front -X)

func _build_truck_shell(path: String) -> void:
	_start("TruckShell")
	_box("dark", Vector3(0, 0.66, 0), Vector3(7.0, 0.22, 1.9))
	_box("dark", Vector3(-0.1, 0.78, 0), Vector3(5.4, 0.12, 2.05))
	_box("chrome", Vector3(-0.6, 0.66, 1.02), Vector3(1.1, 0.46, 0.42))
	_box("dark", Vector3(3.35, 1.55, 1.12), Vector3(0.12, 1.7, 0.12))
	var cx := 1.15
	_box("cargo_white", Vector3(cx, 2.06, 0), Vector3(4.5, 2.16, 2.42))
	_box("tarp", Vector3(cx, 3.16, 0), Vector3(4.6, 0.1, 2.5))
	for side in [-1.0, 1.0]:
		_box("paint_blue", Vector3(cx, 1.42, side * 1.215), Vector3(4.3, 0.86, 0.03))
	for side in [-1.0, 1.0]:
		for rx in [cx - 2.15, cx - 1.1, cx - 0.05, cx + 1.0, cx + 2.15]:
			_box("dark", Vector3(rx, 2.06, side * 1.235), Vector3(0.08, 2.16, 0.05))
	_box("dark", Vector3(3.42, 2.06, 0), Vector3(0.06, 2.16, 0.08))
	_box("dark", Vector3(3.42, 2.06, 1.16), Vector3(0.06, 2.16, 0.1))
	_box("dark", Vector3(3.42, 2.06, -1.16), Vector3(0.06, 2.16, 0.1))
	_box("recess", Vector3(3.42, 2.06, 0), Vector3(0.05, 2.0, 2.15))
	var cabx := -2.35
	_box("truck_yellow", Vector3(cabx, 1.78, 0), Vector3(2.2, 1.86, 2.26))
	_box("truck_yellow", Vector3(cabx, 2.74, 0), Vector3(2.2, 0.1, 2.3))
	_box("truck_yellow", Vector3(cabx - 1.22, 2.62, 0), Vector3(0.36, 0.1, 2.24))
	_box("cargo_white", Vector3(cabx - 0.1, 2.81, 0), Vector3(1.7, 0.06, 1.9))
	_box("dark", Vector3(cabx - 1.12, 2.05, 0), Vector3(0.03, 0.84, 2.06))
	_box("glass_clear", Vector3(cabx - 1.135, 2.05, 0), Vector3(0.02, 0.74, 1.96))
	for side in [-1.0, 1.0]:
		_box("dark", Vector3(cabx - 0.15, 2.04, side * 1.145), Vector3(1.05, 0.7, 0.03))
		_box("glass_clear", Vector3(cabx - 0.15, 2.04, side * 1.16), Vector3(0.95, 0.6, 0.02))
		_box("dark", Vector3(cabx - 1.0, 2.15, side * 1.3), Vector3(0.06, 0.06, 0.24))
		_box("truck_yellow", Vector3(cabx - 1.02, 2.02, side * 1.42), Vector3(0.06, 0.32, 0.16))
	_box("dark", Vector3(cabx - 1.11, 1.22, 0), Vector3(0.06, 0.56, 1.7))
	for gy in [1.08, 1.22, 1.36]:
		_box("chrome", Vector3(cabx - 1.145, gy, 0), Vector3(0.02, 0.06, 1.3))
	_box("dark", Vector3(cabx - 1.16, 0.68, 0), Vector3(0.22, 0.26, 2.32))
	_box("chrome", Vector3(cabx - 1.17, 0.76, 0), Vector3(0.05, 0.06, 2.2))
	for side in [-1.0, 1.0]:
		_box("head", Vector3(cabx - 1.135, 0.92, side * 0.78), Vector3(0.06, 0.2, 0.34))
		_box("tail", Vector3(cabx - 1.135, 0.92, side * 1.02), Vector3(0.06, 0.16, 0.16))
		_box("tail", Vector3(3.44, 1.0, side * 0.9), Vector3(0.06, 0.18, 0.3))
		_box("dark", Vector3(-2.55, 1.12, side * 1.16), Vector3(1.1, 0.08, 0.4))
		_box("dark", Vector3(1.95, 1.06, side * 1.16), Vector3(1.9, 0.08, 0.46))
		_box("dark", Vector3(2.86, 0.62, side * 1.1), Vector3(0.06, 0.62, 0.44))
	_box("cargo_white", Vector3(cabx - 1.275, 0.62, 0), Vector3(0.03, 0.2, 0.56))
	# Cab interior for the driver view: dashboard, steering wheel, seat.
	_box("dark", Vector3(cabx - 0.95, 1.95, 0), Vector3(0.22, 0.2, 1.9))
	_box("dark", Vector3(cabx - 0.35, 1.72, 0), Vector3(0.55, 1.15, 0.9))
	_box("paint_white", Vector3(cabx - 0.95, 2.02, 0), Vector3(0.05, 0.16, 1.86))
	_commit_meshes()
	_save(path)


# ------------------------------------------------------- CNG auto-rickshaw (front +Z)

func _build_cng_shell(path: String) -> void:
	_start("CngShell")
	# Floor and lower green body.
	_box("dark", Vector3(0, 0.36, 0), Vector3(1.3, 0.12, 2.45))
	_box("paint_green", Vector3(0, 0.8, 0), Vector3(1.32, 0.76, 2.5))
	_box("paint_green", Vector3(0, 1.16, -0.05), Vector3(1.36, 0.1, 2.36))
	# Nose / hood and front fender.
	_box("paint_green", Vector3(0, 0.86, 1.22), Vector3(1.12, 0.52, 0.34))
	_box("paint_green", Vector3(0, 0.9, 0.94), Vector3(0.44, 0.34, 0.62))
	# Black front fascia.
	_box("dark", Vector3(0, 1.0, 1.3), Vector3(0.98, 0.4, 0.1))
	_box("chrome", Vector3(0, 0.98, 1.36), Vector3(0.22, 0.14, 0.04))
	for side in [-1.0, 1.0]:
		_box("dark", Vector3(side * 0.76, 1.0, 1.28), Vector3(0.04, 0.36, 0.1))
		_box("tail", Vector3(side * 0.46, 0.88, 1.345), Vector3(0.12, 0.06, 0.02))
		_box("tail", Vector3(side * 0.5, 1.05, -1.27), Vector3(0.16, 0.16, 0.04))
	# Rear wall.
	_box("paint_green", Vector3(0, 1.28, -1.22), Vector3(1.3, 1.0, 0.12))
	# Roof: stacked boxes for a rounded canopy.
	_box("paint_green", Vector3(0, 1.74, -0.05), Vector3(1.36, 0.1, 2.4))
	_box("paint_green", Vector3(0, 1.84, -0.05), Vector3(1.14, 0.12, 2.3))
	_box("paint_green", Vector3(0, 1.93, -0.05), Vector3(0.82, 0.08, 2.12))
	# Front and rear pillars (dark).
	for side in [-1.0, 1.0]:
		_box("dark", Vector3(side * 0.62, 1.44, 0.92), Vector3(0.08, 0.62, 0.08))
		_box("dark", Vector3(side * 0.64, 1.44, -1.08), Vector3(0.09, 0.62, 0.09))
		_box("dark", Vector3(side * 0.66, 1.24, -0.08), Vector3(0.05, 0.06, 1.9))
		# Mirrors.
		_box("dark", Vector3(side * 0.76, 1.36, 0.9), Vector3(0.05, 0.05, 0.18))
		_box("dark", Vector3(side * 0.84, 1.32, 0.96), Vector3(0.04, 0.22, 0.14))
		# Side grab handle.
		_box("chrome", Vector3(side * 0.68, 1.34, -0.1), Vector3(0.03, 0.03, 0.5))
	# Windshield frame (top + bottom bars) and wiper.
	_box("dark", Vector3(0, 1.74, 0.9), Vector3(1.3, 0.07, 0.1))
	_box("dark", Vector3(0, 1.17, 1.02), Vector3(1.3, 0.08, 0.12))
	_box("dark", Vector3(0.12, 1.4, 1.02), Vector3(0.03, 0.06, 0.5)) # wiper (approx, rotated below)
	# Interior: seats, dashboard, handlebar.
	_box("dark", Vector3(0, 1.22, -0.62), Vector3(1.06, 0.16, 0.54))
	_box("dark", Vector3(0, 1.42, -0.92), Vector3(1.06, 0.58, 0.12))
	_box("dark", Vector3(0, 1.22, 0.32), Vector3(0.5, 0.16, 0.52))
	_box("dark", Vector3(0, 1.2, 0.78), Vector3(1.06, 0.16, 0.26))
	_box("chrome", Vector3(0, 1.42, 0.62), Vector3(0.74, 0.05, 0.05))
	_box("dark", Vector3(0, 1.34, 0.62), Vector3(0.06, 0.16, 0.06))
	_box("dark", Vector3(0, 1.22, 0.6), Vector3(0.22, 0.2, 0.12))
	_box("head", Vector3(0, 1.36, 0.72), Vector3(0.16, 0.1, 0.06))
	_commit_meshes()
	# Rounded windshield glass (tilted) and round headlights as explicit nodes.
	for side in [-1.0, 1.0]:
		_cyl_node(_root, "Headlight" + ("L" if side < 0 else "R"), 0.115, 0.05,
			Vector3(side * 0.33, 1.02, 1.32), Vector3(PI * 0.5, 0, 0), "head")
	_cyl_node(_root, "HeadlightRingL", 0.14, 0.03, Vector3(-0.33, 1.02, 1.31), Vector3(PI * 0.5, 0, 0), "dark")
	_cyl_node(_root, "HeadlightRingR", 0.14, 0.03, Vector3(0.33, 1.02, 1.31), Vector3(PI * 0.5, 0, 0), "dark")
	var glass := _mesh_node(_root, "Windshield", Vector3(1.12, 0.66, 0.03), Vector3(0, 1.46, 0.97), Vector3(-0.36, 0, 0), "glass_clear")
	glass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var wiper := _mesh_node(_root, "Wiper", Vector3(0.03, 0.5, 0.03), Vector3(0.1, 1.42, 1.03), Vector3(-0.36, 0, 0.45), "dark")
	wiper.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_save(path)


# ------------------------------------------------------- motorcycle shell (front +Z)

func _build_motorcycle_shell(path: String) -> void:
	_start("MotorcycleShell")
	_box("paint_blue", Vector3(0, 0.72, 0.05), Vector3(0.3, 0.24, 1.15))    # frame/tank
	_box("paint_blue", Vector3(0, 0.95, 0.25), Vector3(0.36, 0.22, 0.6))    # tank
	_box("dark", Vector3(0, 0.86, -0.35), Vector3(0.3, 0.12, 0.72))        # seat
	_box("dark", Vector3(0, 0.5, -0.15), Vector3(0.26, 0.36, 0.62))        # engine
	_box("chrome", Vector3(0.17, 0.42, -0.5), Vector3(0.08, 0.08, 0.8))    # exhaust
	_box("dark", Vector3(0, 0.5, 0.62), Vector3(0.12, 0.72, 0.12))         # fork
	_box("dark", Vector3(0, 1.12, 0.52), Vector3(0.62, 0.05, 0.05))        # handlebar
	_box("chrome", Vector3(0, 1.14, 0.62), Vector3(0.14, 0.14, 0.14))      # headlight housing
	_box("head", Vector3(0, 1.14, 0.7), Vector3(0.1, 0.1, 0.04))
	_box("paint_blue", Vector3(0, 0.62, 0.78), Vector3(0.2, 0.06, 0.5))    # front fender
	_box("paint_blue", Vector3(0, 0.66, -0.8), Vector3(0.22, 0.06, 0.42))  # rear fender
	_box("tail", Vector3(0, 0.74, -1.0), Vector3(0.12, 0.08, 0.05))
	_commit_meshes()
	_save(path)


# ------------------------------------------------------------ drivable roots

func _build_drivables() -> void:
	# car
	_build_root("Car", "res://scenes/vehicle/car.tscn",
		"res://scenes/vehicle/car_shell.tscn", 0.0,
		Vector3(1.86, 1.3, 4.2), Vector3(0, 0.9, 0),
		Vector3(-0.36, 1.42, 0.02), 7.0,
		[
			{"name": "WheelFL", "pos": Vector3(-0.86, 0.35, 1.3), "r": 0.35, "w": 0.22, "steer": true, "drive": false},
			{"name": "WheelFR", "pos": Vector3(0.86, 0.35, 1.3), "r": 0.35, "w": 0.22, "steer": true, "drive": false},
			{"name": "WheelRL", "pos": Vector3(-0.86, 0.35, -1.3), "r": 0.35, "w": 0.22, "steer": false, "drive": true},
			{"name": "WheelRR", "pos": Vector3(0.86, 0.35, -1.3), "r": 0.35, "w": 0.22, "steer": false, "drive": true},
		], 1100.0)

	# truck: shell is modelled facing -X, rotate it to face +Z
	_build_root("Truck", "res://scenes/vehicle/truck.tscn",
		"res://scenes/vehicle/truck_shell.tscn", PI * 0.5,
		Vector3(2.5, 3.2, 7.4), Vector3(0, 1.65, 0),
		Vector3(-0.4, 2.2, 2.15), 10.5,
		[
			{"name": "WheelFL", "pos": Vector3(-1.02, 0.52, 2.55), "r": 0.52, "w": 0.3, "steer": true, "drive": false},
			{"name": "WheelFR", "pos": Vector3(1.02, 0.52, 2.55), "r": 0.52, "w": 0.3, "steer": true, "drive": false},
			{"name": "WheelML", "pos": Vector3(-0.94, 0.52, -1.95), "r": 0.52, "w": 0.28, "steer": false, "drive": true},
			{"name": "WheelMR", "pos": Vector3(0.94, 0.52, -1.95), "r": 0.52, "w": 0.28, "steer": false, "drive": true},
			{"name": "WheelOL", "pos": Vector3(-1.24, 0.52, -1.95), "r": 0.52, "w": 0.28, "steer": false, "drive": true},
			{"name": "WheelOR", "pos": Vector3(1.24, 0.52, -1.95), "r": 0.52, "w": 0.28, "steer": false, "drive": true},
		], 4200.0)

	# CNG auto-rickshaw (rickshaw.tscn keeps its uid for the landmark references)
	_build_root("Rickshaw", "res://scenes/vehicle/rickshaw.tscn",
		"res://scenes/vehicle/cng_shell.tscn", 0.0,
		Vector3(1.42, 1.7, 2.7), Vector3(0, 0.85, 0),
		Vector3(0, 1.46, 0.68), 5.5,
		[
			{"name": "WheelF", "pos": Vector3(0, 0.29, 1.02), "r": 0.29, "w": 0.16, "steer": true, "drive": false},
			{"name": "WheelRL", "pos": Vector3(-0.64, 0.3, -0.72), "r": 0.3, "w": 0.16, "steer": false, "drive": true},
			{"name": "WheelRR", "pos": Vector3(0.64, 0.3, -0.72), "r": 0.3, "w": 0.16, "steer": false, "drive": true},
		], 380.0)

	# motorcycle
	_build_root("Motorcycle", "res://scenes/vehicle/motorcycle.tscn",
		"res://scenes/vehicle/motorcycle_shell.tscn", 0.0,
		Vector3(0.5, 1.2, 2.2), Vector3(0, 0.72, 0),
		Vector3(0, 1.32, 0.05), 4.5,
		[
			{"name": "WheelF", "pos": Vector3(0, 0.32, 0.78), "r": 0.32, "w": 0.14, "steer": true, "drive": false},
			{"name": "WheelR", "pos": Vector3(0, 0.32, -0.72), "r": 0.32, "w": 0.16, "steer": false, "drive": true},
		], 180.0)


func _add_steering_wheel(parent: Node3D, pos: Vector3, radius: float) -> void:
	var tilt := Node3D.new()
	tilt.name = "SteeringWheel"
	tilt.position = pos
	tilt.rotation.x = -1.15
	parent.add_child(tilt)
	var spin := Node3D.new()
	spin.name = "SteeringWheelSpin"
	tilt.add_child(spin)

	var torus := TorusMesh.new()
	torus.inner_radius = radius * 0.84
	torus.outer_radius = radius
	torus.rings = 20
	torus.ring_segments = 8
	var rim := MeshInstance3D.new()
	rim.name = "Rim"
	rim.mesh = torus
	rim.material_override = mats["dark"]
	spin.add_child(rim)

	# Three spokes + hub.
	for i in 3:
		var spoke := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(radius * 0.9, radius * 0.12, radius * 0.1)
		spoke.mesh = bm
		spoke.material_override = mats["dark"]
		var ang := TAU * float(i) / 3.0
		spoke.position = Vector3(cos(ang) * radius * 0.5, 0, -sin(ang) * radius * 0.5)
		spoke.rotation.y = ang
		spoke.name = "Spoke%d" % i
		spin.add_child(spoke)
	var hub := _cyl_node(spin, "Hub", radius * 0.28, 0.05, Vector3.ZERO, Vector3.ZERO, "chrome")


func _add_handlebar(parent: Node3D, pos: Vector3) -> void:
	var pivot := Node3D.new()
	pivot.name = "Handlebar"
	pivot.position = pos
	parent.add_child(pivot)
	var bar := BoxMesh.new()
	bar.size = Vector3(0.72, 0.05, 0.05)
	var mi := MeshInstance3D.new()
	mi.name = "Bar"
	mi.mesh = bar
	mi.material_override = mats["chrome"]
	pivot.add_child(mi)
	for side in [-1.0, 1.0]:
		var grip := MeshInstance3D.new()
		var gm := BoxMesh.new()
		gm.size = Vector3(0.14, 0.06, 0.07)
		grip.mesh = gm
		grip.material_override = mats["dark"]
		grip.position = Vector3(side * 0.3, 0, 0)
		grip.name = "Grip" + ("L" if side < 0 else "R")
		pivot.add_child(grip)


func _build_root(node_name: String, path: String, shell_path: String, shell_rot_y: float,
		col_size: Vector3, col_pos: Vector3, cam_anchor: Vector3, cam_distance: float, wheels: Array, mass: float) -> void:
	_root = VehicleBody3D.new()
	_root.name = node_name
	_root.mass = mass
	_root.collision_layer = 4
	_root.collision_mask = 1
	_root.add_to_group("vehicles", true)

	var script = load(WHEEL_SCRIPT)
	_root.set_script(script)
	_root.set("vehicle_type", _type_for(node_name))

	# Collision.
	var shape := BoxShape3D.new()
	shape.size = col_size
	var col := CollisionShape3D.new()
	col.name = "CollisionShape3D"
	col.shape = shape
	col.position = col_pos
	_root.add_child(col)

	# Shell (visual body without wheels).
	var shell: Node3D = load(shell_path).instantiate()
	shell.name = "Shell"
	shell.rotation.y = shell_rot_y
	_root.add_child(shell)

	# Wheels with visible tire + hub meshes.
	for w in wheels:
		var wheel := VehicleWheel3D.new()
		wheel.name = w["name"]
		wheel.position = w["pos"]
		wheel.wheel_radius = w["r"]
		wheel.use_as_steering = w["steer"]
		wheel.use_as_traction = w["drive"]
		wheel.suspension_stiffness = 34.0
		wheel.suspension_travel = 0.3
		wheel.damping_compression = 0.35
		wheel.damping_relaxation = 0.55
		_root.add_child(wheel)
		var pivot := Node3D.new()
		pivot.name = "Mesh"
		wheel.add_child(pivot)
		_cyl_node(pivot, "Tire", w["r"], w["w"], Vector3.ZERO, Vector3(0, 0, PI * 0.5), "tire")
		_cyl_node(pivot, "Hub", w["r"] * 0.58, w["w"] + 0.03, Vector3.ZERO, Vector3(0, 0, PI * 0.5), "rim")

	# Driver eye point for the first-person camera.
	var anchor := Marker3D.new()
	anchor.name = "CameraAnchor"
	anchor.position = cam_anchor
	_root.add_child(anchor)
	var dist := Marker3D.new()
	dist.name = "CameraDistance"
	dist.position = Vector3(cam_distance, 0, 0)
	_root.add_child(dist)

	if node_name == "Car":
		_add_steering_wheel(_root, Vector3(-0.36, 1.08, 0.58), 0.18)
	elif node_name == "Truck":
		_add_steering_wheel(_root, Vector3(-0.4, 2.02, 2.62), 0.26)
	elif node_name == "Rickshaw":
		_add_handlebar(_root, Vector3(0, 1.42, 0.62))

	_save(path)
	_write_vehicle_type(path, _type_for(node_name))


func _write_vehicle_type(path: String, vtype: String) -> void:
	# PackedScene does not persist the script property set before entry into
	# the tree, so stamp vehicle_type into the root block directly.
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return
	var text := f.get_as_text()
	f.close()
	var root_pos := text.find("type=\"VehicleBody3D\"")
	if root_pos == -1:
		return
	var insert_pos := text.find("\n", text.find("\n", root_pos) + 1)
	# Insert after the collision_layer line inside the root block (before the [node] separator).
	var block_end := text.find("\n[", root_pos)
	if block_end == -1:
		return
	var head := text.substr(0, block_end)
	if head.contains("vehicle_type ="):
		return
	text = head + "\nvehicle_type = \"" + vtype + "\"" + text.substr(block_end)
	var out := FileAccess.open(path, FileAccess.WRITE)
	if out:
		out.store_string(text)
		out.close()
	assert(insert_pos != -1)


func _type_for(node_name: String) -> String:
	match node_name:
		"Truck": return "truck"
		"Rickshaw": return "rickshaw"
		"Motorcycle": return "motorcycle"
	return "car"
