extends SceneTree
## Generates enterable buildings:
##   scenes/environment/landmarks/judge_court.tscn  (exterior + full court interior)
##   scenes/interiors/house_interior_a.tscn ... _d.tscn  (4 unique house layouts)
##
## Interiors are built from merged boxes (one mesh per material) + box colliders.
## Run: godot --headless --path . --script tools/build_interiors.gd

var mats := {}
var _st := {}
var _root: Node3D
var _body: StaticBody3D


func _initialize() -> void:
	for key in ["plaster_white", "plaster_beige", "plaster_trim", "wall_cream", "concrete", "floor_tile",
			"brick", "brick_wall", "carpet", "wood", "glass", "dark", "metal", "chrome", "roof",
			"fabric_blue", "fabric_maroon", "fabric_mustard", "fabric_white", "fabric_dark", "green"]:
		mats[key] = _mat_for(key)
	_build_judge_court()
	_build_house_a()
	_build_house_b()
	_build_house_c()
	_build_house_d()
	_build_main_court_interior()
	quit(0)


func _mat_for(key: String) -> Material:
	match key:
		"plaster_white": return load("res://assets/materials/plaster_white.tres")
		"plaster_beige": return load("res://assets/materials/plaster_beige.tres")
		"plaster_trim": return load("res://assets/materials/plaster_trim.tres")
		"wall_cream": return load("res://assets/materials/wall_cream.tres")
		"concrete": return load("res://assets/materials/concrete.tres")
		"floor_tile": return load("res://assets/materials/floor_tile.tres")
		"brick": return load("res://assets/materials/brick.tres")
		"brick_wall": return load("res://assets/materials/brick_wall.tres")
		"carpet": return load("res://assets/materials/carpet_red.tres")
		"wood": return load("res://assets/materials/wood.tres")
		"glass": return load("res://assets/materials/glass.tres")
		"dark": return load("res://assets/materials/chassis_dark.tres")
		"metal": return load("res://assets/materials/metal.tres")
		"chrome": return load("res://assets/materials/chrome.tres")
		"roof": return load("res://assets/materials/roof.tres")
		"fabric_blue": return load("res://assets/materials/fabric_blue.tres")
		"fabric_maroon": return load("res://assets/materials/fabric_maroon.tres")
		"fabric_mustard": return load("res://assets/materials/fabric_mustard.tres")
		"fabric_white": return load("res://assets/materials/fabric_white.tres")
		"fabric_dark": return load("res://assets/materials/fabric_dark.tres")
		"green": return load("res://assets/materials/car_paint_green.tres")
	return null


# ------------------------------------------------------------ geometry helpers

func _begin(root_name: String) -> void:
	_st.clear()
	_root = Node3D.new()
	_root.name = root_name
	_body = StaticBody3D.new()
	_body.name = "Colliders"
	_body.collision_layer = 1
	_body.collision_mask = 1
	_root.add_child(_body)


func _s(key: String) -> SurfaceTool:
	if not _st.has(key):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		_st[key] = st
	return _st[key]


func _quad(st: SurfaceTool, p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, n: Vector3) -> void:
	for p in [p0, p1, p2, p0, p2, p3]:
		st.set_normal(n)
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


func _solid(key: String, c: Vector3, s: Vector3) -> void:
	# Visual box + box collider.
	_box(key, c, s)
	_collider(c, s)


func _collider(c: Vector3, s: Vector3) -> void:
	var shape := BoxShape3D.new()
	shape.size = s
	var cs := CollisionShape3D.new()
	cs.shape = shape
	cs.position = c
	_body.add_child(cs)



func _ramp_collider(center: Vector3, size: Vector3, rot_x: float = 0.0, rot_z: float = 0.0) -> void:
	# Invisible inclined collider so the player can walk up a staircase.
	var shape := BoxShape3D.new()
	shape.size = size
	var cs := CollisionShape3D.new()
	cs.shape = shape
	cs.position = center
	cs.rotation = Vector3(rot_x, 0.0, rot_z)
	_body.add_child(cs)


func _commit_meshes(parent: Node) -> void:
	for key in _st.keys():
		var mesh: ArrayMesh = _st[key].commit()
		if mesh == null:
			continue
		var mi := MeshInstance3D.new()
		mi.name = key.capitalize().replace("_", "")
		mi.mesh = mesh
		mi.material_override = mats[key]
		parent.add_child(mi)


func _light(parent: Node, pos: Vector3, energy: float = 1.4, rng: float = 11.0) -> void:
	var l := OmniLight3D.new()
	l.position = pos
	l.light_energy = energy
	l.omni_range = rng
	l.light_color = Color(1.0, 0.96, 0.86)
	parent.add_child(l)


func _trigger(parent: Node, node_name: String, pos: Vector3, size: Vector3, props: Dictionary) -> Area3D:
	var area := Area3D.new()
	area.name = node_name
	area.position = pos
	area.set_script(load("res://scripts/door_interaction.gd"))
	for k in props.keys():
		area.set(k, props[k])
	var cs := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	cs.shape = shape
	area.add_child(cs)
	parent.add_child(area)
	return area


func _marker(parent: Node, node_name: String, pos: Vector3) -> void:
	var m := Marker3D.new()
	m.name = node_name
	m.position = pos
	parent.add_child(m)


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
		if c.scene_file_path != "":
			continue
		_assign_owner(c, owner)


# ------------------------------------------------------------ furniture helpers

func _table(cx: float, cz: float, w: float, d: float, h: float = 0.78, y0: float = 0.0) -> void:
	_box("wood", Vector3(cx, y0 + h, cz), Vector3(w, 0.08, d))
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			_box("wood", Vector3(cx + sx * (w * 0.5 - 0.08), y0 + h * 0.5, cz + sz * (d * 0.5 - 0.08)), Vector3(0.08, h, 0.08))
	_collider(Vector3(cx, y0 + h * 0.5, cz), Vector3(w, h, d))


func _chair(cx: float, cz: float, facing: String = "+z", color: String = "fabric_dark", y0: float = 0.0) -> void:
	_box(color, Vector3(cx, y0 + 0.45, cz), Vector3(0.46, 0.08, 0.46))
	_box("wood", Vector3(cx, y0 + 0.22, cz), Vector3(0.08, 0.44, 0.08))
	var back := Vector3(cx, y0 + 0.72, cz)
	match facing:
		"+z": back.z -= 0.2
		"-z": back.z += 0.2
		"+x": back.x -= 0.2
		"-x": back.x += 0.2
	if facing == "+z" or facing == "-z":
		_box("wood", back, Vector3(0.46, 0.5, 0.07))
	else:
		_box("wood", back, Vector3(0.07, 0.5, 0.46))


func _sofa(cx: float, cz: float, w: float, facing: String = "+z", color: String = "fabric_blue") -> void:
	# Seat along X; `facing` = direction the seat looks.
	var d := 0.85
	_box(color, Vector3(cx, 0.3, cz), Vector3(w, 0.38, d))
	var back_z := cz + (0.36 if facing == "+z" else -0.36)
	if facing == "+z" or facing == "-z":
		_box(color, Vector3(cx, 0.68, back_z), Vector3(w, 0.72, 0.2))
		_box(color, Vector3(cx - w * 0.5 + 0.08, 0.5, cz), Vector3(0.16, 0.5, d))
		_box(color, Vector3(cx + w * 0.5 - 0.08, 0.5, cz), Vector3(0.16, 0.5, d))
	_collider(Vector3(cx, 0.4, cz), Vector3(w, 0.8, d))


func _tv(cx: float, cz: float, w: float = 1.4) -> void:
	_box("wood", Vector3(cx, 0.3, cz), Vector3(w, 0.6, 0.4))
	_box("dark", Vector3(cx, 1.05, cz), Vector3(w * 0.85, 0.8, 0.06))
	_box("dark", Vector3(cx, 0.66, cz), Vector3(0.3, 0.08, 0.25))
	_collider(Vector3(cx, 0.35, cz), Vector3(w, 0.7, 0.4))


func _bed(cx: float, cz: float, w: float = 1.5, length: float = 2.0, rot: String = "x", color: String = "fabric_white") -> void:
	# rot "x": bed length along X. rot "z": length along Z.
	var sx := length if rot == "x" else w
	var sz := w if rot == "x" else length
	_box("wood", Vector3(cx, 0.2, cz), Vector3(sx, 0.3, sz))
	_box(color, Vector3(cx, 0.45, cz), Vector3(sx - 0.12, 0.2, sz - 0.12))
	_box("fabric_mustard", Vector3(cx, 0.52, cz + (0.2 if rot == "x" else 0.35)), Vector3(sx - 0.22, 0.08, sz * 0.55))
	# Pillow at the negative end.
	var pillow := Vector3(cx, 0.6, cz)
	if rot == "x":
		pillow.x -= length * 0.5 - 0.3
		_box("fabric_white", pillow, Vector3(0.42, 0.14, w - 0.35))
	else:
		pillow.z -= length * 0.5 - 0.3
		_box("fabric_white", pillow, Vector3(w - 0.35, 0.14, 0.42))
	# Headboard.
	var hb := Vector3(cx, 0.7, cz)
	if rot == "x":
		hb.x -= length * 0.5
		_box("wood", hb, Vector3(0.08, 1.0, sz))
	else:
		hb.z -= length * 0.5
		_box("wood", hb, Vector3(sx, 1.0, 0.08))
	_collider(Vector3(cx, 0.35, cz), Vector3(sx, 0.7, sz))


func _wardrobe(cx: float, cz: float, w: float, color: String = "wood", along_x: bool = true) -> void:
	var sx := w if along_x else 0.55
	var sz := 0.55 if along_x else w
	_box(color, Vector3(cx, 1.0, cz), Vector3(sx, 2.0, sz))
	_box("chrome", Vector3(cx, 1.05, cz + (sz * 0.5 + 0.01)), Vector3(0.06, 0.3, 0.03))
	_collider(Vector3(cx, 1.0, cz), Vector3(sx, 2.0, sz))


func _kitchen_counter(cx: float, cz: float, w: float, along_x: bool = true) -> void:
	var sx := w if along_x else 0.6
	var sz := 0.6 if along_x else w
	_box("concrete", Vector3(cx, 0.45, cz), Vector3(sx, 0.9, sz))
	_box("plaster_white", Vector3(cx, 0.94, cz), Vector3(sx + 0.04, 0.07, sz + 0.04))
	_collider(Vector3(cx, 0.47, cz), Vector3(sx, 0.94, sz))


func _sink(cx: float, cz: float, along_x: bool = true) -> void:
	_box("chrome", Vector3(cx, 0.99, cz), Vector3(0.5 if along_x else 0.4, 0.05, 0.4 if along_x else 0.5))
	_box("chrome", Vector3(cx, 1.15, cz - (0.2 if along_x else 0.0)), Vector3(0.04, 0.28, 0.04))


func _stove(cx: float, cz: float, along_x: bool = true) -> void:
	_box("dark", Vector3(cx, 0.99, cz), Vector3(0.6 if along_x else 0.5, 0.08, 0.5 if along_x else 0.6))
	for i in 2:
		_box("metal", Vector3(cx + (i - 0.5) * 0.26 if along_x else cx, 1.04, cz if along_x else cz + (i - 0.5) * 0.26), Vector3(0.16, 0.04, 0.16))


func _fridge(cx: float, cz: float) -> void:
	_box("chrome", Vector3(cx, 0.95, cz), Vector3(0.7, 1.9, 0.65))
	_box("dark", Vector3(cx, 1.25, cz + 0.34), Vector3(0.05, 0.35, 0.03))
	_collider(Vector3(cx, 0.95, cz), Vector3(0.7, 1.9, 0.65))


func _shower(cx: float, cz: float) -> void:
	# Shower tray + glass panel + head.
	_box("floor_tile", Vector3(cx, 0.06, cz), Vector3(1.0, 0.12, 1.0))
	_box("glass", Vector3(cx + 0.5, 1.1, cz), Vector3(0.04, 2.0, 1.0))
	_box("chrome", Vector3(cx - 0.25, 2.05, cz - 0.3), Vector3(0.05, 0.05, 0.4))
	_box("chrome", Vector3(cx - 0.25, 1.95, cz - 0.08), Vector3(0.16, 0.05, 0.16))


func _toilet(cx: float, cz: float, facing: String = "+z") -> void:
	_box("fabric_white", Vector3(cx, 0.22, cz), Vector3(0.42, 0.42, 0.55))
	var tank := Vector3(cx, 0.6, cz)
	if facing == "+z": tank.z -= 0.22
	else: tank.z += 0.22
	_box("fabric_white", tank, Vector3(0.42, 0.42, 0.16))
	_collider(Vector3(cx, 0.4, cz), Vector3(0.42, 0.8, 0.55))


func _basin(cx: float, cz: float) -> void:
	_box("fabric_white", Vector3(cx, 0.8, cz), Vector3(0.5, 0.16, 0.4))
	_box("chrome", Vector3(cx, 0.9, cz), Vector3(0.05, 0.16, 0.05))


func _bookshelf(cx: float, cz: float, w: float, h: float = 2.0, along_x: bool = true) -> void:
	var sx := w if along_x else 0.4
	var sz := 0.4 if along_x else w
	_box("wood", Vector3(cx, h * 0.5, cz), Vector3(sx, h, sz))
	for i in int(h / 0.4):
		_box("fabric_maroon" if i % 2 == 0 else "fabric_blue", Vector3(cx, 0.25 + i * 0.4, cz), Vector3((sx - 0.12), 0.24, sz + 0.02))
	_collider(Vector3(cx, h * 0.5, cz), Vector3(sx, h, sz))


func _desk(cx: float, cz: float, w: float = 1.6, d: float = 0.8) -> void:
	_box("wood", Vector3(cx, 0.76, cz), Vector3(w, 0.08, d))
	_box("wood", Vector3(cx - w * 0.5 + 0.08, 0.38, cz), Vector3(0.08, 0.76, d))
	_box("wood", Vector3(cx + w * 0.5 - 0.08, 0.38, cz), Vector3(0.08, 0.76, d))
	_collider(Vector3(cx, 0.4, cz), Vector3(w, 0.8, d))


func _bench(cx: float, cz: float, w: float, y0: float = 0.0) -> void:
	_box("wood", Vector3(cx, y0 + 0.42, cz), Vector3(w, 0.08, 0.42))
	_box("fabric_maroon", Vector3(cx, y0 + 0.48, cz + 0.02), Vector3(w - 0.08, 0.04, 0.38))
	_box("wood", Vector3(cx, y0 + 0.7, cz - 0.18), Vector3(w, 0.5, 0.07))
	for sx in [-1.0, 1.0]:
		_box("wood", Vector3(cx + sx * (w * 0.5 - 0.1), y0 + 0.24, cz), Vector3(0.08, 0.42, 0.38))
	_collider(Vector3(cx, y0 + 0.35, cz), Vector3(w, 0.7, 0.45))


# ------------------------------------------------------------ Judge Court

func _build_judge_court() -> void:
	_st.clear()
	var court := StaticBody3D.new()
	court.name = "JudgeCourt"
	court.collision_layer = 1
	court.collision_mask = 1
	_root = court
	_body = court

	# ---------- Exterior ----------
	# Main block 24 x 12 x 10.5, brick with white trims.
	_solid("brick_wall", Vector3(0, 5.25, 0), Vector3(24, 10.5, 12))
	_box("plaster_white", Vector3(0, 0.5, 0.1), Vector3(24.6, 1.0, 12.6))
	_box("plaster_white", Vector3(0, 5.25, 0.1), Vector3(24.3, 0.35, 12.5))
	_box("plaster_white", Vector3(0, 10.45, 0), Vector3(24.8, 0.4, 12.8))
	_box("plaster_white", Vector3(0, 11.0, 0), Vector3(24.2, 0.5, 12.2))
	# Parapet.
	_box("brick_wall", Vector3(0, 11.7, 6.05), Vector3(24.3, 0.9, 0.3))
	_box("plaster_white", Vector3(0, 12.2, 6.05), Vector3(24.5, 0.14, 0.4))
	# Windows (two floors).
	for f in 2:
		var wy := 2.6 + f * 3.6
		for i in 6:
			var wx := -10.0 + i * 4.0
			if f == 0 and absf(wx) < 2.0:
				continue
			_box("dark", Vector3(wx, wy, 6.03), Vector3(1.6, 2.3, 0.1))
			_box("plaster_white", Vector3(wx, wy + 1.22, 6.05), Vector3(1.9, 0.14, 0.18))
			_box("plaster_white", Vector3(wx, wy - 1.22, 6.05), Vector3(1.9, 0.14, 0.2))
			_box("plaster_white", Vector3(wx, wy, 6.05), Vector3(0.1, 2.3, 0.14))
	# Portico: 4 white columns, entablature, pediment, steps.
	for px in [-4.4, -1.6, 1.6, 4.4]:
		_box("plaster_white", Vector3(px, 2.5, 8.4), Vector3(0.55, 5.0, 0.55))
		_box("plaster_white", Vector3(px, 0.3, 8.4), Vector3(0.75, 0.6, 0.75))
		_box("plaster_white", Vector3(px, 4.85, 8.4), Vector3(0.75, 0.3, 0.75))
	_box("plaster_white", Vector3(0, 5.15, 8.2), Vector3(11.0, 0.5, 2.6))
	_box("plaster_white", Vector3(0, 5.9, 8.2), Vector3(11.4, 0.3, 3.0))
	# Pediment prism.
	var hw := 5.6
	_box("plaster_white", Vector3(0, 6.55, 8.35), Vector3(11.2, 0.5, 2.8))
	_box("plaster_white", Vector3(0, 7.05, 8.35), Vector3(8.6, 0.5, 2.8))
	_box("plaster_white", Vector3(0, 7.45, 8.35), Vector3(5.4, 0.4, 2.8))
	# Sign board.
	_box("dark", Vector3(0, 6.55, 9.8), Vector3(6.2, 0.8, 0.12))
	_box("plaster_white", Vector3(0, 6.55, 9.86), Vector3(3.6, 0.32, 0.05))
	# Door + steps.
	_box("wood", Vector3(0, 1.25, 6.06), Vector3(2.2, 2.5, 0.12))
	_box("plaster_white", Vector3(0, 2.6, 6.05), Vector3(2.8, 0.2, 0.2))
	for s in 3:
		_box("concrete", Vector3(0, 0.12 + s * 0.18, 6.9 + s * 0.5), Vector3(6.0, 0.36 - s * 0.12, 0.6))
	# Side wings windows (west/east).
	for side in [-1.0, 1.0]:
		for f in 2:
			for k in 2:
				var wz := -3.0 + k * 6.0
				_box("dark", Vector3(side * 12.03, 2.6 + f * 3.6, wz), Vector3(0.1, 2.3, 1.6))

	_commit_meshes(court)

	# ---------- Interior (underground at y = -90) ----------
	var interior := Node3D.new()
	interior.name = "Interior"
	interior.position = Vector3(0, -90, 0)
	_root.add_child(interior)
	_st.clear()
	var ibody := StaticBody3D.new()
	ibody.name = "InteriorBody"
	ibody.collision_layer = 1
	ibody.collision_mask = 1
	interior.add_child(ibody)
	_body = ibody
	_build_court_rooms(interior)

	# Entrance / exit triggers.
	_trigger(_root, "Entrance", Vector3(0, 1.3, 7.5), Vector3(2.6, 2.6, 0.9), {
		"use_relative": true, "relative_offset": Vector3(0, -91.1, -1.1),
		"cooldown_seconds": 1.2})
	_trigger(interior, "Exit", Vector3(0, 1.2, 7.8), Vector3(2.6, 2.4, 0.7), {
		"return_to_entry": true, "cooldown_seconds": 1.2})
	_marker(interior, "Spawn", Vector3(0, 0.2, 6.4))

	_save("res://scenes/environment/landmarks/judge_court.tscn")


func _build_court_rooms(interior: Node3D) -> void:
	# Interior local coords: x -12..12, z -8..8, floor y=0, ceiling 4.4.
	# Floor + ceiling.
	_box("floor_tile", Vector3(0, -0.1, 0), Vector3(24, 0.2, 16))
	_collider(Vector3(0, -0.1, 0), Vector3(24, 0.2, 16))
	_box("plaster_white", Vector3(0, 4.4, 0), Vector3(24, 0.2, 16))
	# Outer walls (with south entrance opening x -1.3..1.3).
	var H := 4.3
	_solid("wall_cream", Vector3(0, H * 0.5, -8), Vector3(24, H, 0.3))
	_solid("wall_cream", Vector3(-6.65, H * 0.5, 8), Vector3(10.7, H, 0.3))
	_solid("wall_cream", Vector3(6.65, H * 0.5, 8), Vector3(10.7, H, 0.3))
	_box("wall_cream", Vector3(0, 3.9, 8), Vector3(2.6, 0.8, 0.3))
	_solid("wall_cream", Vector3(-12, H * 0.5, 0), Vector3(0.3, H, 16))
	_solid("wall_cream", Vector3(12, H * 0.5, 0), Vector3(0.3, H, 16))

	# --- partition walls ---
	# Courtroom south wall z=-1.0 (x -11.7..1) with doorway x -7..-2.5.
	_solid("wall_cream", Vector3(-9.4, H * 0.5, -1.0), Vector3(4.6, H, 0.25))
	_solid("wall_cream", Vector3(-0.75, H * 0.5, -1.0), Vector3(3.5, H, 0.25))
	_box("wall_cream", Vector3(-4.75, 3.9, -1.0), Vector3(4.5, 0.8, 0.25))
	# Judge's chamber south wall z=-1.0 (x 2..11.7), doorway x 5..7.
	_solid("wall_cream", Vector3(3.3, H * 0.5, -1.0), Vector3(2.6, H, 0.25))
	_solid("wall_cream", Vector3(9.35, H * 0.5, -1.0), Vector3(4.7, H, 0.25))
	_box("wall_cream", Vector3(6.0, 3.9, -1.0), Vector3(2.0, 0.8, 0.25))
	# Divider between courtroom and judge's chamber (x=1.5, z -7.7..-1).
	_solid("wall_cream", Vector3(1.5, H * 0.5, -4.4), Vector3(0.25, H, 6.6))
	# South band wall at z=2.5 (x -11.7..11.7) with doorways.
	# hallway open x -2.4..2.4
	_solid("wall_cream", Vector3(-9.5, H * 0.5, 2.5), Vector3(4.4, H, 0.25))   # records wall left
	_solid("wall_cream", Vector3(-8.3, H * 0.5, 2.5), Vector3(0.1, H, 0.25))
	_solid("wall_cream", Vector3(-6.4, H * 0.5, 2.5), Vector3(0.8, H, 0.25))
	_solid("wall_cream", Vector3(-4.2, H * 0.5, 2.5), Vector3(1.6, H, 0.25))
	_solid("wall_cream", Vector3(-2.4, H * 0.5, 2.5), Vector3(0.5, H, 0.25))
	_solid("wall_cream", Vector3(2.4, H * 0.5, 2.5), Vector3(0.4, H, 0.25))
	_solid("wall_cream", Vector3(4.05, H * 0.5, 2.5), Vector3(2.6, H, 0.25))  # toilet wall
	_solid("wall_cream", Vector3(2.45, H * 0.5, 2.5), Vector3(0.1, H, 0.25))
	_solid("wall_cream", Vector3(9.05, H * 0.5, 2.5), Vector3(5.3, H, 0.25))  # stair lobby wall
	# Records room (x -11.7..-6) / clerk office (x -6..-2.4) divider at x=-6.
	_solid("wall_cream", Vector3(-6.0, H * 0.5, 5.1), Vector3(0.25, H, 5.2))
	# Toilet partition (x 2.4..5.5, z 2.5..5.2) -> wall at z=5.2 and x=5.5.
	_solid("wall_cream", Vector3(4.0, H * 0.5, 5.2), Vector3(3.0, H, 0.25))
	_solid("wall_cream", Vector3(5.5, H * 0.5, 6.5), Vector3(0.25, H, 2.8))

	# --- courtroom furniture (x -11.7..1.4, z -7.7..-1.1) ---
	_box("carpet", Vector3(-5.5, 0.02, -3.2), Vector3(9.6, 0.04, 4.2))
	# Judge bench platform + desk + chair.
	_box("wood", Vector3(-6.0, 0.2, -6.9), Vector3(6.4, 0.4, 1.8))
	_collider(Vector3(-6.0, 0.2, -6.9), Vector3(6.4, 0.4, 1.8))
	_box("wood", Vector3(-6.0, 0.82, -7.25), Vector3(6.0, 0.84, 0.7))
	_box("fabric_maroon", Vector3(-6.0, 1.32, -7.35), Vector3(1.0, 0.2, 0.7))
	_box("fabric_maroon", Vector3(-6.0, 1.95, -7.6), Vector3(1.0, 1.3, 0.14))
	_box("wood", Vector3(-6.0, 1.3, -7.55), Vector3(1.2, 0.16, 0.12))
	# National emblem on wall above bench.
	_box("green", Vector3(-6.0, 3.0, -7.86), Vector3(0.9, 0.9, 0.05))
	_box("carpet", Vector3(-6.0, 3.0, -7.84), Vector3(0.4, 0.4, 0.05))
	# Witness box.
	_box("wood", Vector3(-10.6, 0.55, -4.6), Vector3(1.0, 1.1, 1.0))
	_collider(Vector3(-10.6, 0.55, -4.6), Vector3(1.0, 1.1, 1.0))
	# Lawyer tables + chairs.
	_table(-8.2, -3.6, 2.4, 0.9)
	_table(-4.6, -3.6, 2.4, 0.9)
	_chair(-8.7, -4.15, "-z")
	_chair(-7.7, -4.15, "-z")
	_chair(-5.1, -4.15, "-z")
	_chair(-4.1, -4.15, "-z")
	# Bar rail.
	_box("wood", Vector3(-6.6, 0.45, -2.95), Vector3(7.6, 0.9, 0.12))
	# Public gallery benches.
	for i in 3:
		_bench(-6.5, -2.3 + i * 0.62, 7.2)
	# --- judge's chamber (x 1.7..11.7, z -7.7..-1.1) ---
	_box("carpet", Vector3(6.5, 0.02, -4.4), Vector3(6.4, 0.04, 4.6))
	_desk(9.4, -5.2, 2.0, 0.9)
	_chair(9.4, -6.0, "+z", "fabric_maroon")
	_bookshelf(4.4, -7.4, 4.4, 2.2)
	_wardrobe(11.3, -6.6, 1.4, "wood", false)
	_table(4.8, -2.6, 2.0, 1.0)
	_chair(4.8, -3.4, "+z")
	_chair(4.8, -1.8, "-z")
	# --- records room (x -11.7..-6, z 2.6..7.8) ---
	_bookshelf(-11.3, 5.0, 4.2, 2.2, false)
	_bookshelf(-8.6, 7.4, 3.6, 2.2)
	_table(-8.6, 4.6, 2.0, 1.0)
	_chair(-8.6, 5.3, "-z")
	# --- clerk office (x -6..-2.4, z 2.6..7.8) ---
	_desk(-4.2, 4.2, 2.0, 0.8)
	_chair(-4.2, 3.65, "-z")
	_desk(-4.2, 6.6, 2.0, 0.8)
	_chair(-4.2, 6.05, "-z")
	_wardrobe(-2.75, 5.2, 1.4, "wood", false)
	# --- toilets (x 2.4..5.4, z 2.6..5.1) ---
	_toilet(2.9, 3.4, "+z")
	_basin(5.0, 3.2)
	_shower(4.6, 4.4)
	# --- entrance hall (x -2.4..2.4, z 2.6..7.8) ---
	_bench(-1.9, 5.4, 0.9)
	_bench(1.9, 5.4, 0.9)
	_box("dark", Vector3(0, 2.2, 7.84), Vector3(1.8, 1.0, 0.06)) # notice board
	_box("wood", Vector3(0, 1.2, 5.2), Vector3(1.2, 2.4, 0.1))   # name board
	# --- corridor benches + mezzanine balcony + stairs ---
	_bench(-3.0, 1.9, 1.6)
	# Mezzanine floor (over corridor west part) y=2.3.
	_box("wood", Vector3(-8.25, 2.25, 0.75), Vector3(7.1, 0.14, 3.3))
	_collider(Vector3(-8.25, 2.25, 0.75), Vector3(7.1, 0.14, 3.3))
	# Railings.
	_box("wood", Vector3(-4.75, 2.85, 0.75), Vector3(0.08, 1.0, 3.3))
	_box("wood", Vector3(-8.25, 2.85, 2.4), Vector3(7.1, 1.0, 0.08))
	# Stairs (x -11.5..-8.5 rising from east to west up to balcony).
	var steps := 10
	for i in steps:
		var x := -8.6 - i * 0.28
		var y := 2.3 * float(i + 1) / float(steps) * 0.5
		_box("wood", Vector3(x, y, 0.9), Vector3(0.3, 0.14, 1.3))
	# Ramp collider over the steps (x -8.5 at y=0 -> x -11.5 at y=2.3).
	_ramp_collider(Vector3(-9.95, 1.15, 0.9), Vector3(1.3, 0.2, 3.86), 0.0, -atan2(2.3, 3.1))

	_marker(interior, "RoomCourtroom", Vector3(-5.5, 0.2, -4.2))
	_marker(interior, "RoomJudgeChamber", Vector3(6.5, 0.2, -4.2))
	_marker(interior, "RoomRecords", Vector3(-8.5, 0.2, 5.2))
	_marker(interior, "RoomClerkOffice", Vector3(-4.2, 0.2, 5.0))
	_marker(interior, "RoomToilets", Vector3(3.8, 0.2, 3.8))
	_marker(interior, "RoomCorridor", Vector3(0.0, 0.2, 0.8))
	_marker(interior, "RoomEntranceHall", Vector3(0.0, 0.2, 5.5))
	_marker(interior, "RoomBalcony", Vector3(-8.25, 2.5, 0.75))

	_light(interior, Vector3(0, 3.6, 5.0), 1.6, 12.0)
	_light(interior, Vector3(-5.5, 3.6, 0.8), 1.3, 10.0)
	_light(interior, Vector3(5.5, 3.6, 0.8), 1.3, 10.0)
	_light(interior, Vector3(-6.0, 3.6, -4.2), 1.6, 12.0)
	_light(interior, Vector3(6.5, 3.6, -4.2), 1.3, 10.0)
	_light(interior, Vector3(-8.5, 3.6, 5.2), 1.2, 9.0)

	_commit_meshes(interior)


# ------------------------------------------------------------ houses

func _house_shell(w: float, d: float, wall: String, floor_key: String = "floor_tile") -> void:
	# Floor + ceiling + outer walls with a south door opening at x=+1.4.
	_box(floor_key, Vector3(0, -0.1, 0), Vector3(w, 0.2, d))
	_collider(Vector3(0, -0.1, 0), Vector3(w, 0.2, d))
	_box("plaster_white", Vector3(0, 2.95, 0), Vector3(w, 0.2, d))
	var hx := w * 0.5
	var hz := d * 0.5
	var H := 2.85
	_solid(wall, Vector3(0, H * 0.5, -hz), Vector3(w, H, 0.25))
	_solid(wall, Vector3(-hx, H * 0.5, 0), Vector3(0.25, H, d))
	_solid(wall, Vector3(hx, H * 0.5, 0), Vector3(0.25, H, d))
	# South wall: door opening x 0.9..2.1
	_solid(wall, Vector3((-hx + 0.9) * 0.5, H * 0.5, hz), Vector3(hx + 0.9, H, 0.25))
	_solid(wall, Vector3((2.1 + hx) * 0.5, H * 0.5, hz), Vector3(hx - 2.1, H, 0.25))


func _house_door(interior: Node3D, sz: float, spawn: Vector3) -> void:
	_box("wood", Vector3(1.5, 1.15, sz), Vector3(1.2, 2.3, 0.1))
	_marker(interior, "Spawn", spawn)
	_trigger(interior, "Exit", Vector3(1.5, 1.1, sz + 0.35), Vector3(1.6, 2.2, 0.5), {
		"return_to_entry": true, "cooldown_seconds": 1.2})


func _build_house_a() -> void:
	# Compact 1-bedroom home: 8 x 6.
	_begin("HouseInteriorA")
	var interior := Node3D.new()
	interior.name = "Interior"
	_root.add_child(interior)
	var st_saved := _st.duplicate()
	_house_shell(8.0, 6.0, "wall_cream")
	# Partition walls.
	_solid("wall_cream", Vector3(-1.5, 1.4, 0.4), Vector3(5.0, 2.8, 0.2))     # living | kitchen divider
	_solid("wall_cream", Vector3(2.4, 1.4, -1.3), Vector3(0.2, 2.8, 3.4))      # bedroom west wall
	_solid("wall_cream", Vector3(2.4, 1.4, 1.4), Vector3(3.2, 2.8, 0.2))       # bath north wall
	# Living room (x -4..-1.5, z 0.5..3): sofa, TV, table.
	_sofa(-3.4, 1.2, 1.8, "-z", "fabric_blue")
	_tv(-3.85, 2.6, 1.5)
	_table(-1.9, 1.8, 0.9, 0.6, 0.45)
	# Kitchen (x -4..-1.5, z -3..0.4).
	_kitchen_counter(-2.35, -2.55, 3.0, true)
	_stove(-3.0, -2.55)
	_sink(-2.0, -2.55)
	_fridge(-3.5, 0.0)
	_kitchen_counter(-3.75, -1.4, 2.0, false)
	# Bedroom (x 2.5..4, z -3..1.3) - actually x -0.9? Bedroom on right side.
	_bed(3.1, -1.8, 1.4, 2.0, "z", "fabric_white")
	_wardrobe(3.7, 0.6, 1.2, "wood", false)
	_tv(2.9, -2.8, 1.0)
	# Bathroom (x 0.9..3.9, z 1.4..3): shower, toilet, basin.
	_shower(0.2, 2.2)
	_toilet(2.2, 2.4, "-z")
	_basin(3.3, 2.2)
	_light(interior, Vector3(-2.5, 2.5, 1.6), 1.3, 8.0)
	_light(interior, Vector3(2.6, 2.5, -1.0), 1.2, 8.0)
	_marker(interior, "RoomLiving", Vector3(-2.5, 0.2, 1.6))
	_marker(interior, "RoomKitchen", Vector3(-2.8, 0.2, -1.6))
	_marker(interior, "RoomBedroom", Vector3(3.0, 0.2, -1.8))
	_marker(interior, "RoomBathroom", Vector3(2.0, 0.2, 2.2))
	_house_door(interior, 3.0, Vector3(1.5, 0.2, 2.5))
	_commit_meshes(interior)
	_save("res://scenes/interiors/house_interior_a.tscn")
	_st = st_saved


func _build_house_b() -> void:
	# 2-bedroom home: 9 x 7.
	_begin("HouseInteriorB")
	var interior := Node3D.new()
	interior.name = "Interior"
	_root.add_child(interior)
	var st_saved := _st.duplicate()
	_house_shell(9.0, 7.0, "plaster_white")
	# hallway to bedrooms at back
	_solid("wall_cream", Vector3(-2.0, 1.4, -0.6), Vector3(5.0, 2.8, 0.2))
	_solid("wall_cream", Vector3(2.6, 1.4, -1.6), Vector3(0.2, 2.8, 3.8))
	_solid("wall_cream", Vector3(0.6, 1.4, 1.4), Vector3(3.0, 2.8, 0.2))
	_solid("wall_cream", Vector3(-0.6, 1.4, -3.3), Vector3(2.6, 2.8, 0.2))
	# living room bottom-left
	_sofa(-3.2, 1.4, 2.0, "-z", "fabric_maroon")
	_tv(-3.7, 2.9, 1.6)
	_table(-1.6, 2.0, 1.0, 0.6, 0.45)
	_bookshelf(-1.0, -0.1, 1.6, 2.0)
	# kitchen right
	_kitchen_counter(3.6, 3.0, 2.6, true)
	_stove(3.0, 3.0)
	_sink(4.0, 3.0)
	_fridge(4.0, 0.0)
	_kitchen_counter(1.9, 1.8, 2.2, false)
	# bedroom 1 (left back)
	_bed(-3.4, -2.2, 1.5, 2.0, "z", "fabric_white")
	_wardrobe(-0.9, -2.4, 1.4, "wood", false)
	_tv(-2.6, -0.8, 0.9)
	# bedroom 2 (right back)
	_bed(1.6, -2.2, 1.3, 1.9, "z", "fabric_blue")
	_wardrobe(2.9, -2.4, 1.2, "wood", false)
	# bathroom
	_shower(1.8, 2.6)
	_toilet(3.3, 2.6, "-z")
	_basin(2.6, 0.6)
	_light(interior, Vector3(-2.0, 2.5, 2.0), 1.3, 8.0)
	_light(interior, Vector3(-2.0, 2.5, -2.2), 1.2, 8.0)
	_light(interior, Vector3(2.4, 2.5, -2.0), 1.2, 8.0)
	_light(interior, Vector3(2.4, 2.5, 2.2), 1.2, 8.0)
	_marker(interior, "RoomLiving", Vector3(-2.0, 0.2, 2.0))
	_marker(interior, "RoomKitchen", Vector3(3.0, 0.2, 2.0))
	_marker(interior, "RoomBedroom", Vector3(-2.6, 0.2, -2.2))
	_marker(interior, "RoomBedroom2", Vector3(1.6, 0.2, -2.2))
	_marker(interior, "RoomBathroom", Vector3(2.4, 0.2, 1.6))
	_house_door(interior, 3.5, Vector3(1.5, 0.2, 3.0))
	_commit_meshes(interior)
	_save("res://scenes/interiors/house_interior_b.tscn")
	_st = st_saved


func _build_house_c() -> void:
	# Open-plan 1-bedroom + study: 7 x 6.
	_begin("HouseInteriorC")
	var interior := Node3D.new()
	interior.name = "Interior"
	_root.add_child(interior)
	var st_saved := _st.duplicate()
	_house_shell(7.0, 6.0, "wall_cream")
	# Partition: bedroom left back, bath back right.
	_solid("wall_cream", Vector3(-1.75, 1.4, -1.1), Vector3(3.0, 2.8, 0.2))
	_solid("wall_cream", Vector3(-0.25, 1.4, -2.2), Vector3(0.2, 2.8, 2.2))
	# Open living / kitchen in front
	_sofa(-2.2, 1.6, 2.0, "-z", "fabric_mustard")
	_tv(-2.8, 3.0, 1.4)
	_table(-0.6, 2.2, 1.0, 0.6, 0.45)
	_kitchen_counter(2.6, 2.6, 2.4, true)
	_stove(2.0, 2.6)
	_sink(3.0, 2.6)
	_fridge(3.1, 0.6)
	_kitchen_counter(1.6, 1.4, 1.8, false)
	# Bedroom
	_bed(-2.4, -2.4, 1.4, 2.0, "z", "fabric_white")
	_wardrobe(-0.9, -1.8, 1.0, "wood", false)
	# Study nook
	_desk(1.0, -2.2, 1.4, 0.7)
	_chair(1.0, -2.75, "+z")
	_bookshelf(2.9, -2.4, 1.6, 2.0, false)
	# Bathroom
	_shower(0.6, 0.6)
	_toilet(2.2, 0.4, "+z")
	_basin(1.5, 0.9)
	_light(interior, Vector3(-1.5, 2.5, 1.5), 1.3, 8.0)
	_light(interior, Vector3(1.4, 2.5, -1.2), 1.2, 8.0)
	_marker(interior, "RoomLiving", Vector3(-1.5, 0.2, 1.8))
	_marker(interior, "RoomKitchen", Vector3(2.4, 0.2, 1.8))
	_marker(interior, "RoomBedroom", Vector3(-2.4, 0.2, -2.2))
	_marker(interior, "RoomStudy", Vector3(1.6, 0.2, -1.6))
	_marker(interior, "RoomBathroom", Vector3(1.4, 0.2, 0.5))
	_house_door(interior, 3.0, Vector3(1.5, 0.2, 2.5))
	_commit_meshes(interior)
	_save("res://scenes/interiors/house_interior_c.tscn")
	_st = st_saved


func _build_house_d() -> void:
	# Large 3-room family home: 9.5 x 7.
	_begin("HouseInteriorD")
	var interior := Node3D.new()
	interior.name = "Interior"
	_root.add_child(interior)
	var st_saved := _st.duplicate()
	_house_shell(9.5, 7.0, "plaster_beige")
	# Corridor + rooms.
	_solid("wall_cream", Vector3(-1.0, 1.4, 0.8), Vector3(6.0, 2.8, 0.2))
	_solid("wall_cream", Vector3(2.4, 1.4, -1.4), Vector3(0.2, 2.8, 3.6))
	_solid("wall_cream", Vector3(-1.0, 1.4, -1.6), Vector3(0.2, 2.8, 3.2))
	_solid("wall_cream", Vector3(0.4, 1.4, 1.6), Vector3(3.2, 2.8, 0.2))
	# living room left front
	_sofa(-3.6, 1.6, 2.2, "-z", "fabric_blue")
	_tv(-4.1, 3.2, 1.8)
	_table(-2.0, 2.2, 1.2, 0.7, 0.45)
	_bookshelf(-1.0, -0.5, 1.8, 2.0)
	# kitchen right front
	_kitchen_counter(3.8, 3.1, 2.8, true)
	_stove(3.2, 3.1)
	_sink(4.2, 3.1)
	_fridge(4.3, 0.9)
	_kitchen_counter(2.4, 1.9, 2.0, false)
	# bedroom 1 (left back)
	_bed(-3.7, -2.4, 1.5, 2.0, "z", "fabric_white")
	_wardrobe(-1.0, -2.6, 1.4, "wood", false)
	_tv(-2.8, -0.9, 0.9)
	# bedroom 2 (right back)
	_bed(1.4, -2.4, 1.4, 2.0, "z", "fabric_maroon")
	_wardrobe(2.9, -2.6, 1.2, "wood", false)
	# bathroom
	_shower(1.6, 2.6)
	_toilet(3.1, 2.6, "-z")
	_basin(2.4, 0.9)
	_light(interior, Vector3(-2.2, 2.5, 2.0), 1.3, 8.0)
	_light(interior, Vector3(-2.0, 2.5, -2.2), 1.2, 8.0)
	_light(interior, Vector3(2.2, 2.5, -2.2), 1.2, 8.0)
	_light(interior, Vector3(2.2, 2.5, 2.2), 1.2, 8.0)
	_marker(interior, "RoomLiving", Vector3(-2.4, 0.2, 2.0))
	_marker(interior, "RoomKitchen", Vector3(3.2, 0.2, 2.2))
	_marker(interior, "RoomBedroom", Vector3(-2.8, 0.2, -2.4))
	_marker(interior, "RoomBedroom2", Vector3(1.6, 0.2, -2.4))
	_marker(interior, "RoomBathroom", Vector3(2.4, 0.2, 1.6))
	_house_door(interior, 3.5, Vector3(1.5, 0.2, 3.0))
	_commit_meshes(interior)
	_save("res://scenes/interiors/house_interior_d.tscn")
	_st = st_saved


# ------------------------------------------------------------ Main Judge Court interior (2 floors)

func _wall_x(z: float, x0: float, x1: float, y0: float, h: float, gaps: Array, mat: String = "wall_cream") -> void:
	# Wall along X at depth z from x0..x1 with door openings (gaps: [[a,b], ...]).
	var cur := x0
	var sorted := gaps.duplicate()
	sorted.sort_custom(func(a, b): return a[0] < b[0])
	for g in sorted:
		if g[0] > cur:
			_solid(mat, Vector3((cur + g[0]) * 0.5, y0 + h * 0.5, z), Vector3(g[0] - cur, h, 0.25))
		_box(mat, Vector3((g[0] + g[1]) * 0.5, y0 + h - 0.3, z), Vector3(g[1] - g[0], 0.6, 0.25))
		cur = maxf(cur, g[1])
	if cur < x1:
		_solid(mat, Vector3((cur + x1) * 0.5, y0 + h * 0.5, z), Vector3(x1 - cur, h, 0.25))


func _wall_z(x: float, z0: float, z1: float, y0: float, h: float, gaps: Array, mat: String = "wall_cream") -> void:
	var cur := z0
	var sorted := gaps.duplicate()
	sorted.sort_custom(func(a, b): return a[0] < b[0])
	for g in sorted:
		if g[0] > cur:
			_solid(mat, Vector3(x, y0 + h * 0.5, (cur + g[0]) * 0.5), Vector3(0.25, h, g[0] - cur))
		_box(mat, Vector3(x, y0 + h - 0.3, (g[0] + g[1]) * 0.5), Vector3(0.25, 0.6, g[1] - g[0]))
		cur = maxf(cur, g[1])
	if cur < z1:
		_solid(mat, Vector3(x, y0 + h * 0.5, (cur + z1) * 0.5), Vector3(0.25, h, z1 - cur))


func _courtroom(cx: float, cz: float, w: float, d: float, y0: float = 0.0, carpet: bool = true, door_x: float = 0.0) -> void:
	# A courtroom laid out inside a w x d rectangle centred at (cx, cz).
	# `door_x` is the x of the corridor doorway: the gallery leaves an aisle there.
	var z_north := cz - d * 0.5
	var z_south := cz + d * 0.5
	if door_x == 0.0:
		door_x = cx
	if carpet:
		_box("carpet", Vector3(cx, y0 + 0.02, cz + 0.25), Vector3(w - 2.0, 0.04, d - 2.6))
	# Wood-panelled wall behind the bench + national emblem.
	var panel_w := minf(w * 0.6, 8.5)
	_box("wood", Vector3(cx, y0 + 1.45, z_north + 0.16), Vector3(panel_w, 2.9, 0.08))
	_box("green", Vector3(cx, y0 + 2.78, z_north + 0.22), Vector3(0.92, 0.92, 0.05))
	_box("fabric_mustard", Vector3(cx, y0 + 2.78, z_north + 0.21), Vector3(0.62, 0.62, 0.05))
	# Raised dais + bench.
	var dais_w := minf(w * 0.55, 7.2)
	_box("wood", Vector3(cx, y0 + 0.11, z_north + 1.15), Vector3(dais_w, 0.22, 2.0))
	_collider(Vector3(cx, y0 + 0.11, z_north + 1.15), Vector3(dais_w, 0.22, 2.0))
	_box("wood", Vector3(cx, y0 + 0.78, z_north + 0.80), Vector3(dais_w - 0.4, 0.9, 0.7))
	_box("wood", Vector3(cx, y0 + 1.26, z_north + 0.80), Vector3(dais_w - 0.1, 0.1, 0.9))
	_collider(Vector3(cx, y0 + 0.75, z_north + 0.80), Vector3(dais_w - 0.4, 1.5, 0.7))
	# Judge's high chair.
	_box("fabric_maroon", Vector3(cx, y0 + 1.32, z_north + 0.66), Vector3(0.92, 0.14, 0.55))
	_box("fabric_maroon", Vector3(cx, y0 + 1.72, z_north + 0.40), Vector3(0.92, 0.86, 0.14))
	_box("wood", Vector3(cx, y0 + 1.6, z_north + 0.28), Vector3(1.04, 1.55, 0.08))
	# Witness box (west side).
	_box("wood", Vector3(cx - w * 0.5 + 1.3, y0 + 0.55, z_north + 3.5), Vector3(1.1, 1.1, 1.1))
	_collider(Vector3(cx - w * 0.5 + 1.3, y0 + 0.55, z_north + 3.5), Vector3(1.1, 1.1, 1.1))
	# Clerk desk beside the bench.
	_table(cx + 1.9, z_north + 2.6, 2.0, 0.8, 0.78, y0)
	_chair(cx + 1.9, z_north + 2.15, "-z", "fabric_dark", y0)
	# Lawyer tables + chairs.
	var tz := z_north + d * 0.5
	var tx := maxf(w * 0.24, 2.9)
	_table(cx - tx, tz, 2.2, 0.9, 0.78, y0)
	_table(cx + tx, tz, 2.2, 0.9, 0.78, y0)
	_chair(cx - tx, tz - 0.62, "-z", "fabric_dark", y0)
	_chair(cx + tx, tz - 0.62, "-z", "fabric_dark", y0)
	# Bar rail with a gap at the aisle.
	_box("wood", Vector3(cx - w * 0.25, y0 + 0.45, tz + 0.95), Vector3(w * 0.42, 0.9, 0.12))
	_box("wood", Vector3(cx + w * 0.25, y0 + 0.45, tz + 0.95), Vector3(w * 0.42, 0.9, 0.12))
	# Public gallery benches: two blocks with a clear centre aisle at the door.
	var gx0 := cx - w * 0.5 + 1.3
	var gx1 := cx + w * 0.5 - 1.3
	var aisle_half := 1.15
	var rows := clampi(int((z_south - tz - 1.3) / 0.62), 2, 5)
	for i in rows:
		var bz := tz + 1.45 + i * 0.62
		var lw := (door_x - aisle_half) - gx0
		if lw > 0.8:
			_bench(gx0 + lw * 0.5, bz, lw, y0)
		var rw := gx1 - (door_x + aisle_half)
		if rw > 0.8:
			_bench(door_x + aisle_half + rw * 0.5, bz, rw, y0)
	# Ceiling beams.
	for bi in 4:
		var bx := cx - w * 0.5 + (float(bi) + 0.5) * w / 4.0
		_box("wood", Vector3(bx, y0 + 3.62, cz), Vector3(0.22, 0.28, d - 0.4))


func _door_frame(cx: float, width: float, z: float, y0: float, door_h: float = 2.7, floor_h: float = 3.8) -> void:
	# White-wood door frame with an open leaf, lintel and wall infill above.
	var jamb := 0.14
	for sx in [-1.0, 1.0]:
		_box("wood", Vector3(cx + sx * (width * 0.5 - jamb * 0.5), y0 + door_h * 0.5, z), Vector3(jamb, door_h, 0.34))
	_box("wood", Vector3(cx, y0 + door_h + 0.08, z), Vector3(width + 0.2, 0.16, 0.34))
	var fill_bottom := door_h + 0.16
	var fill_h := floor_h - fill_bottom
	if fill_h > 0.05:
		_box("wall_cream", Vector3(cx, y0 + fill_bottom + fill_h * 0.5, z), Vector3(width, fill_h, 0.25))
	# Open door leaves folded back into the room (visual only).
	for sx in [-1.0, 1.0]:
		_box("wood", Vector3(cx + sx * (width * 0.5 - 0.05), y0 + (door_h - 0.06) * 0.5, z - 0.42), Vector3(0.06, door_h - 0.06, 0.72))


func _label(parent: Node, text: String, pos: Vector3, rot_y: float = 0.0, size: int = 40, pixel: float = 0.0045, color: Color = Color(0.1, 0.08, 0.06)) -> void:
	var l := Label3D.new()
	var clean := text.replace(" ", "_").replace("<", "").replace(">", "").replace("-", "").replace("'", "")
	l.name = "Sign_%s_%d" % [clean, parent.get_child_count()]
	l.text = text
	l.font_size = size
	l.pixel_size = pixel
	l.modulate = color
	l.outline_size = maxi(4, int(size / 5.0))
	l.outline_modulate = Color(1.0, 0.96, 0.88)
	l.shaded = false
	l.double_sided = false
	l.position = pos
	l.rotation.y = rot_y
	parent.add_child(l)


func _window_frame(cx: float, y0: float, z: float, w: float = 1.6, h: float = 2.0) -> void:
	# Decorative interior window: dark glass + white frame and mullions.
	_box("glass", Vector3(cx, y0 + 1.6, z), Vector3(w, h, 0.06))
	var f := 0.12
	_box("plaster_trim", Vector3(cx, y0 + 1.6 + h * 0.5, z + 0.02), Vector3(w + 0.3, f, 0.14))
	_box("plaster_trim", Vector3(cx, y0 + 1.6 - h * 0.5, z + 0.02), Vector3(w + 0.3, f, 0.14))
	for sx in [-1.0, 1.0]:
		_box("plaster_trim", Vector3(cx + sx * w * 0.5, y0 + 1.6, z + 0.02), Vector3(f, h, 0.14))
	_box("plaster_trim", Vector3(cx, y0 + 1.6, z + 0.03), Vector3(0.08, h, 0.1))
	_box("plaster_trim", Vector3(cx, y0 + 2.05, z + 0.03), Vector3(w, 0.08, 0.1))


func _notice_board(cx: float, y0: float, z: float) -> void:
	_box("wood", Vector3(cx, y0 + 1.75, z), Vector3(1.9, 1.1, 0.06))
	_box("fabric_dark", Vector3(cx, y0 + 1.75, z + 0.035), Vector3(1.7, 0.9, 0.02))
	for i in 4:
		var px := cx - 0.6 + float(i) * 0.4
		_box("fabric_white", Vector3(px, y0 + 1.82 + (0.08 if i % 2 == 0 else -0.06), z + 0.05), Vector3(0.28, 0.34, 0.01))


func _build_main_court_interior() -> void:
	# Sits INSIDE the 4-storey Judge Court building (same footprint/storeys) so the
	# upper-floor verandas look out over the real street.
	_begin("MainCourtInterior")
	var interior := Node3D.new()
	interior.name = "Interior"
	_root.add_child(interior)
	var st_saved := _st.duplicate()

	const HX := 31.0       # half width  (x -31..31)
	const ZN := -5.0       # north wall z
	const ZS := 4.5        # south facade z (door line)
	const FH := 3.8        # storey height
	const NF := 4          # ground + 3 upper floors
	const TOP := 15.2
	const COR_Z := 1.8     # corridor / veranda wall
	const SW0 := -30.8     # stairwell x range
	const SW1 := -24.4
	const HOL0 := -3.4     # stairwell open hole z range
	const HOL1 := 1.8
	const ROOM_X := [-8.0, 0.0, 8.0, 16.0]
	const D_C1 := -15.5    # doorway x positions
	const D_JUDGE := -4.0
	const D_CLERK := 4.0
	const D_RECORDS := 12.0
	const D_C2 := 23.75
	const OFFICE_HALF := 1.0
	const DOOR_H := 2.7

	var zc := (ZN + ZS) * 0.5
	var depth := ZS - ZN

	# Ground floor slab + roof ceiling.
	_box("floor_tile", Vector3(0, -0.1, zc), Vector3(HX * 2, 0.2, depth))
	_collider(Vector3(0, -0.1, zc), Vector3(HX * 2, 0.2, depth))
	_box("plaster_white", Vector3(0, TOP + 0.1, zc), Vector3(HX * 2, 0.2, depth))

	# Outer walls (north, east, west full height).
	_solid("wall_cream", Vector3(0, TOP * 0.5, ZN), Vector3(HX * 2, TOP, 0.3))
	_solid("wall_cream", Vector3(HX, TOP * 0.5, zc), Vector3(0.3, TOP, depth))
	_solid("wall_cream", Vector3(-HX, TOP * 0.5, zc), Vector3(0.3, TOP, depth))
	# South wall only on the ground floor (entrance x -1.3..1.3), upper floors
	# are open verandas backed by the building facade.
	_solid("wall_cream", Vector3((-HX - 1.3) * 0.5, FH * 0.5, ZS), Vector3(HX - 1.3, FH, 0.3))
	_solid("wall_cream", Vector3((1.3 + HX) * 0.5, FH * 0.5, ZS), Vector3(HX - 1.3, FH, 0.3))
	_box("wall_cream", Vector3(0, FH - 0.4, ZS), Vector3(2.6, 0.8, 0.3))
	# Entrance door frame + open leaves (ground floor).
	_door_frame(0.0, 2.6, ZS, 0.0, DOOR_H, FH)

	# ---- Upper floor slabs (with the stairwell hole) ----
	for f in range(1, NF):
		var sy := float(f) * FH - 0.08
		_box("floor_tile", Vector3((-24.4 + HX) * 0.5, sy, zc), Vector3(HX + 24.4, 0.16, depth))
		_collider(Vector3((-24.4 + HX) * 0.5, sy, zc), Vector3(HX + 24.4, 0.16, depth))
		_box("floor_tile", Vector3((SW0 + SW1) * 0.5, sy, (ZN + HOL0) * 0.5), Vector3(SW1 - SW0, 0.16, HOL0 - ZN))
		_collider(Vector3((SW0 + SW1) * 0.5, sy, (ZN + HOL0) * 0.5), Vector3(SW1 - SW0, 0.16, HOL0 - ZN))
		_box("floor_tile", Vector3((SW0 + SW1) * 0.5, sy, (HOL1 + ZS) * 0.5), Vector3(SW1 - SW0, 0.16, ZS - HOL1))
		_collider(Vector3((SW0 + SW1) * 0.5, sy, (HOL1 + ZS) * 0.5), Vector3(SW1 - SW0, 0.16, ZS - HOL1))
		_box("floor_tile", Vector3(-31.0, sy, zc), Vector3(0.4, 0.16, depth))
		_collider(Vector3(-31.0, sy, zc), Vector3(0.4, 0.16, depth))

	# Wide doorways: the player capsule is 1.0 m across, so every opening is at
	# least 2.0 m (offices) / 2.7-3.0 m (courtrooms) for comfortable clearance.
	var door_gaps := [
		[D_C1 - 1.5, D_C1 + 1.5],
		[D_JUDGE - OFFICE_HALF, D_JUDGE + OFFICE_HALF],
		[D_CLERK - OFFICE_HALF, D_CLERK + OFFICE_HALF],
		[D_RECORDS - OFFICE_HALF, D_RECORDS + OFFICE_HALF],
		[D_C2 - 1.35, D_C2 + 1.35],
	]

	# ---- Per-floor walls, verandas, stairs, furniture ----
	for f in NF:
		var y0 := float(f) * FH
		_wall_x(COR_Z, SW1, HX, y0, FH, door_gaps)
		for rx in ROOM_X:
			_wall_z(rx, ZN, COR_Z, y0, FH, [])
		_wall_z(SW1, ZN, COR_Z, y0, FH, [])
		if f >= 1:
			# Invisible veranda edge barrier (building facade is the visible front).
			for i in 12:
				var ax := -HX + (float(i) + 0.5) * (2.0 * HX / 12.0)
				_collider(Vector3(ax, y0 + 0.47, ZS), Vector3(5.0, 0.95, 0.3))
		# Stairs: even floor -> east lane ascending north; odd -> west lane ascending south.
		if f < NF - 1:
			var lane_x := -25.95 if f % 2 == 0 else -29.25
			var steps := 14
			var rise := FH / float(steps)
			for i in steps:
				var z := (HOL1 - (float(i) + 0.5) * (HOL1 - HOL0) / float(steps)) if f % 2 == 0 else (HOL0 + (float(i) + 0.5) * (HOL1 - HOL0) / float(steps))
				_box("wood", Vector3(lane_x, y0 + (float(i) + 1) * rise * 0.5, z), Vector3(2.9, (float(i) + 1) * rise, 0.38))
			var run := HOL1 - HOL0
			var rlen := sqrt(run * run + FH * FH)
			var ang := atan2(FH, run) * (1.0 if f % 2 == 0 else -1.0)
			_ramp_collider(Vector3(lane_x, y0 + FH * 0.5, (HOL0 + HOL1) * 0.5), Vector3(2.9, 0.2, rlen), ang, 0.0)

		# Door frames + room name signs.
		_door_frame(D_C1, 3.0, COR_Z, y0, DOOR_H, FH)
		_door_frame(D_JUDGE, 2.0, COR_Z, y0, DOOR_H, FH)
		_door_frame(D_CLERK, 2.0, COR_Z, y0, DOOR_H, FH)
		_door_frame(D_RECORDS, 2.0, COR_Z, y0, DOOR_H, FH)
		_door_frame(D_C2, 2.7, COR_Z, y0, DOOR_H, FH)
		var c1 := 1 + f * 2
		_label(interior, "COURTROOM %d" % c1, Vector3(D_C1, y0 + 3.22, COR_Z + 0.155), 0.0, 38, 0.0042)
		_label(interior, "COURTROOM %d" % (c1 + 1), Vector3(D_C2, y0 + 3.22, COR_Z + 0.155), 0.0, 38, 0.0042)
		_label(interior, "JUDGE'S CHAMBER", Vector3(D_JUDGE, y0 + 3.22, COR_Z + 0.155), 0.0, 28, 0.0042)
		_label(interior, "CLERK'S OFFICE", Vector3(D_CLERK, y0 + 3.22, COR_Z + 0.155), 0.0, 28, 0.0042)
		_label(interior, "RECORDS ROOM", Vector3(D_RECORDS, y0 + 3.22, COR_Z + 0.155), 0.0, 28, 0.0042)
		# Floor title + wayfinding signs (stairs are west / left of the entrance).
		var floor_title := "GROUND FLOOR" if f == 0 else ("TOP FLOOR" if f == NF - 1 else "%s FLOOR" % ["FIRST", "SECOND"][f - 1])
		_label(interior, floor_title, Vector3(0.0, y0 + 3.3, COR_Z + 0.155), 0.0, 44, 0.005)
		var stair_txt := "<-- STAIRS TO UPPER FLOORS" if f < NF - 1 else "<-- STAIRS DOWN"
		_label(interior, stair_txt, Vector3(0.0, y0 + 2.62, COR_Z + 0.155), 0.0, 30, 0.0045, Color(0.3, 0.12, 0.08))
		_label(interior, "<-- STAIRS", Vector3(-10.0, y0 + 2.8, COR_Z + 0.155), 0.0, 26, 0.0042, Color(0.3, 0.12, 0.08))
		_label(interior, "COURTROOMS -->", Vector3(19.0, y0 + 2.8, COR_Z + 0.155), 0.0, 26, 0.0042, Color(0.3, 0.12, 0.08))
		# Corridor runner carpet, notice boards, ceiling beams.
		_box("carpet", Vector3((SW1 + HX) * 0.5, y0 + 0.015, 3.15), Vector3(HX - SW1 - 1.0, 0.03, 1.0))
		_notice_board(-9.5, y0, COR_Z + 0.155)
		_notice_board(8.0, y0, COR_Z + 0.155)
		_notice_board(18.0, y0, COR_Z + 0.155)
		for bx in [-20.0, -12.0, -4.0, 4.0, 12.0, 20.0, 28.0]:
			_box("wood", Vector3(bx, y0 + FH - 0.14, 3.15), Vector3(0.22, 0.28, 2.6))
		# Corridor benches on the veranda side.
		_bench(-12.0, 3.95, 2.0, y0)
		_bench(12.0, 3.95, 2.0, y0)

		# --- Rooms (furniture at the right floor height!) ---
		_courtroom(-16.2, (ZN + COR_Z) * 0.5, 16.4, COR_Z - ZN, y0, true, D_C1)
		_courtroom(23.5, (ZN + COR_Z) * 0.5, 15.0, COR_Z - ZN, y0, true, D_C2)
		# Judge / magistrate chamber (x -8..0)
		_box("wood", Vector3(-5.5, y0 + 0.76, -3.4), Vector3(2.2, 0.08, 0.9))
		_box("wood", Vector3(-5.5, y0 + 0.38, -3.4), Vector3(2.0, 0.76, 0.08))
		_box("fabric_maroon", Vector3(-5.5, y0 + 1.18, -4.0), Vector3(0.52, 0.95, 0.12))
		_chair(-5.5, -4.05, "+z", "fabric_maroon", y0)
		_box("wood", Vector3(-7.4, y0 + 1.0, -2.2), Vector3(0.4, 2.0, 2.2))
		_table(-2.7, -1.4, 1.8, 0.9, 0.78, y0)
		_chair(-2.7, -2.0, "-z", "fabric_dark", y0)
		_chair(-2.7, -0.8, "+z", "fabric_dark", y0)
		_window_frame(-4.0, y0, ZN + 0.19, 1.5, 1.9)
		# Clerk office (x 0..8)
		_table(2.0, -3.4, 2.0, 0.8, 0.78, y0)
		_chair(2.0, -4.0, "+z", "fabric_dark", y0)
		_table(5.2, -3.4, 2.0, 0.8, 0.78, y0)
		_chair(5.2, -4.0, "+z", "fabric_dark", y0)
		_box("wood", Vector3(7.4, y0 + 1.0, -2.6), Vector3(0.4, 2.0, 1.6))
		_box("fabric_blue", Vector3(7.38, y0 + 1.35, -2.6), Vector3(0.42, 0.28, 1.4))
		_window_frame(4.0, y0, ZN + 0.19, 1.5, 1.9)
		# Records (x 8..16)
		for sx in [9.4, 11.2, 14.6]:
			_box("wood", Vector3(sx, y0 + 1.0, -4.3), Vector3(0.4, 2.0, 1.2))
			_box("fabric_maroon", Vector3(sx, y0 + 0.6, -4.28), Vector3(0.42, 0.25, 1.18))
			_box("fabric_blue", Vector3(sx, y0 + 1.15, -4.28), Vector3(0.42, 0.25, 1.18))
			_box("fabric_mustard", Vector3(sx, y0 + 1.6, -4.28), Vector3(0.42, 0.22, 1.18))
		_table(12.0, -1.6, 2.2, 0.9, 0.78, y0)
		_chair(12.0, -2.2, "+z", "fabric_dark", y0)

	# Stairwell signage: east wall facing the stairs + landing floor numbers.
	for f in NF:
		var y0 := float(f) * FH
		_label(interior, "STAIRS", Vector3(SW1 - 0.17, y0 + 2.7, -0.8), -PI * 0.5, 40, 0.0045, Color(0.3, 0.12, 0.08))
	for f in range(1, NF):
		_label(interior, "FLOOR %d" % (f + 1), Vector3((SW0 + SW1) * 0.5, float(f) * FH + 2.5, ZN + 0.18), 0.0, 44, 0.005)

	# Entrance hall markers etc.
	_marker(interior, "RoomEntranceHall", Vector3(0, 0.2, 3.2))
	_marker(interior, "RoomCorridor", Vector3(10, 0.2, 3.0))
	_marker(interior, "RoomCourtroom1", Vector3(-16.2, 0.2, -1.5))
	_marker(interior, "RoomCourtroom2", Vector3(23.5, 0.2, -1.5))
	_marker(interior, "RoomJudgeChamber", Vector3(-4.0, 0.2, -2.5))
	_marker(interior, "RoomClerkOffice", Vector3(4.0, 0.2, -2.5))
	_marker(interior, "RoomRecords", Vector3(12.0, 0.2, -2.5))
	_marker(interior, "RoomStairs", Vector3(-27.6, 0.2, -0.8))
	_marker(interior, "RoomCourtroom3", Vector3(-16.2, 4.0, -1.5))
	_marker(interior, "RoomCourtroom4", Vector3(23.5, 4.0, -1.5))
	_marker(interior, "RoomBalcony", Vector3(0, 4.0, 3.4))
	_marker(interior, "RoomFloor3", Vector3(0, 7.8, 3.2))
	_marker(interior, "RoomFloor4", Vector3(0, 11.6, 3.2))
	_marker(interior, "Spawn", Vector3(0, 0.2, 3.4))

	# Veranda benches on upper floors.
	for f in range(1, NF):
		var y0 := float(f) * FH
		_box("wood", Vector3(-20.0, y0 + 0.42, 3.95), Vector3(2.2, 0.1, 0.42))
		_box("wood", Vector3(20.0, y0 + 0.42, 3.95), Vector3(2.2, 0.1, 0.42))

	# Lights per floor.
	for f in NF:
		var ly := float(f) * FH + 3.1
		for lx in [-20.0, -10.0, 0.0, 10.0, 20.0, 27.0]:
			_light(interior, Vector3(lx, ly, -2.0), 1.1, 10.0)
		_light(interior, Vector3(0, ly, 3.3), 1.3, 11.0)
		_light(interior, Vector3(-27.0, ly, 0.0), 1.1, 8.0)

	_commit_meshes(interior)
	_save("res://scenes/interiors/main_court_interior.tscn")
	_st = st_saved
