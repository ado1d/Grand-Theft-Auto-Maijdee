extends SceneTree
## Bakes the Shaheed Minar Road academic building into
## res://scenes/environment/landmarks/academic_building.tscn.
##
## The building follows the Street View reference: a long 4-storey red-brick
## block. Ground floor is brick with white-framed windows; floors 2 and 3 are
## open verandas with brick piers and white balustrades; the top floor is an
## arched loggia with white arch rings and a brick spandrel. Everything is
## merged into a handful of meshes (one per material) to keep draw calls low.
##
## Run: godot --headless --path . --script tools/build_academic_building.gd

const L := 64.0
const BAYS := 20
const BAY_W := 3.2
const FLOOR_H := 3.8
const FLOORS := 4
const TOTAL_H := FLOOR_H * FLOORS
const DEPTH := 9.0
const FRONT_Z := 4.5
const CORE_FRONT_Z := 2.9
const PIER_W := 0.6
const BAY_INNER_W := BAY_W - PIER_W
const WALL_T := 0.35

var brick: SurfaceTool
var trim: SurfaceTool
var glass: SurfaceTool
var recess: SurfaceTool
var door: SurfaceTool

var brick_material: StandardMaterial3D
var trim_material: StandardMaterial3D
var glass_material: StandardMaterial3D
var recess_material: StandardMaterial3D
var door_material: StandardMaterial3D


func _initialize() -> void:
	brick_material = load("res://assets/materials/brick_wall.tres")
	trim_material = load("res://assets/materials/plaster_trim.tres")
	glass_material = load("res://assets/materials/window_dark.tres")
	recess_material = load("res://assets/materials/veranda_shadow.tres")
	door_material = load("res://assets/materials/wood.tres")

	brick = SurfaceTool.new(); brick.begin(Mesh.PRIMITIVE_TRIANGLES)
	trim = SurfaceTool.new(); trim.begin(Mesh.PRIMITIVE_TRIANGLES)
	glass = SurfaceTool.new(); glass.begin(Mesh.PRIMITIVE_TRIANGLES)
	recess = SurfaceTool.new(); recess.begin(Mesh.PRIMITIVE_TRIANGLES)
	door = SurfaceTool.new(); door.begin(Mesh.PRIMITIVE_TRIANGLES)

	_build_core()
	_build_piers()
	_build_ground_floor()
	_build_entrance_door()
	_build_veranda_floors()
	_build_arched_floor()
	_build_roof()
	_build_porch()
	_build_side_walls()
	_build_corner_pilasters()
	_build_internal_stairs()

	_save_scene()


# ---------------------------------------------------------------- helpers

func _quad(st: SurfaceTool, p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, n: Vector3) -> void:
	for p in [p0, p1, p2, p0, p2, p3]:
		st.set_normal(n)
		st.set_uv(_uv_for(p, n))
		st.add_vertex(p)


func _quad_uv(st: SurfaceTool, p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3,
		n0: Vector3, n1: Vector3, n2: Vector3, n3: Vector3,
		uv0: Vector2, uv1: Vector2, uv2: Vector2, uv3: Vector2) -> void:
	for entry in [
		[p0, n0, uv0], [p1, n1, uv1], [p2, n2, uv2],
		[p0, n0, uv0], [p2, n2, uv2], [p3, n3, uv3],
	]:
		st.set_normal(entry[1])
		st.set_uv(entry[2])
		st.add_vertex(entry[0])


func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, n: Vector3) -> void:
	for p in [a, b, c]:
		st.set_normal(n)
		st.set_uv(_uv_for(p, n))
		st.add_vertex(p)


func _uv_for(p: Vector3, n: Vector3) -> Vector2:
	if absf(n.z) > 0.5:
		return Vector2(p.x, -p.y)
	if absf(n.x) > 0.5:
		return Vector2(p.z, -p.y)
	return Vector2(p.x, p.z)


func _box(st: SurfaceTool, c: Vector3, s: Vector3) -> void:
	var h := s * 0.5
	# +Z
	_quad(st, Vector3(c.x - h.x, c.y - h.y, c.z + h.z), Vector3(c.x + h.x, c.y - h.y, c.z + h.z),
		Vector3(c.x + h.x, c.y + h.y, c.z + h.z), Vector3(c.x - h.x, c.y + h.y, c.z + h.z), Vector3(0, 0, 1))
	# -Z
	_quad(st, Vector3(c.x + h.x, c.y - h.y, c.z - h.z), Vector3(c.x - h.x, c.y - h.y, c.z - h.z),
		Vector3(c.x - h.x, c.y + h.y, c.z - h.z), Vector3(c.x + h.x, c.y + h.y, c.z - h.z), Vector3(0, 0, -1))
	# +X
	_quad(st, Vector3(c.x + h.x, c.y - h.y, c.z + h.z), Vector3(c.x + h.x, c.y - h.y, c.z - h.z),
		Vector3(c.x + h.x, c.y + h.y, c.z - h.z), Vector3(c.x + h.x, c.y + h.y, c.z + h.z), Vector3(1, 0, 0))
	# -X
	_quad(st, Vector3(c.x - h.x, c.y - h.y, c.z - h.z), Vector3(c.x - h.x, c.y - h.y, c.z + h.z),
		Vector3(c.x - h.x, c.y + h.y, c.z + h.z), Vector3(c.x - h.x, c.y + h.y, c.z - h.z), Vector3(-1, 0, 0))
	# +Y
	_quad(st, Vector3(c.x - h.x, c.y + h.y, c.z + h.z), Vector3(c.x + h.x, c.y + h.y, c.z + h.z),
		Vector3(c.x + h.x, c.y + h.y, c.z - h.z), Vector3(c.x - h.x, c.y + h.y, c.z - h.z), Vector3(0, 1, 0))
	# -Y
	_quad(st, Vector3(c.x - h.x, c.y - h.y, c.z - h.z), Vector3(c.x + h.x, c.y - h.y, c.z - h.z),
		Vector3(c.x + h.x, c.y - h.y, c.z + h.z), Vector3(c.x - h.x, c.y - h.y, c.z + h.z), Vector3(0, -1, 0))


func _bay_center(i: int) -> float:
	return -L * 0.5 + BAY_W * (float(i) + 0.5)


# ---------------------------------------------------------------- pieces

func _build_core() -> void:
	# Main brick block. Its front face (z = CORE_FRONT_Z) is the back wall of
	# the verandas.
	_box(brick, Vector3(0, TOTAL_H * 0.5, (CORE_FRONT_Z - 4.5) * 0.5),
		Vector3(L, TOTAL_H, CORE_FRONT_Z + 4.5))


func _build_piers() -> void:
	for i in BAYS + 1:
		var x := -L * 0.5 + BAY_W * float(i)
		_box(brick, Vector3(x, TOTAL_H * 0.5, 4.25), Vector3(PIER_W, TOTAL_H, 0.5))
		# White capitals at each upper floor.
		for f in range(1, FLOORS):
			var y0 := float(f) * FLOOR_H
			_box(trim, Vector3(x, y0 + 3.52, 4.24), Vector3(PIER_W + 0.12, 0.2, 0.56))
			_box(trim, Vector3(x, y0 + 0.3, 4.24), Vector3(PIER_W + 0.1, 0.16, 0.54))


func _window_at(cx: float, cy: float, w: float, h: float, z: float, mullions: int = 1) -> void:
	# Dark glass, white frame and a central mullion. `z` is the wall plane.
	_box(glass, Vector3(cx, cy, z - 0.08), Vector3(w, h, 0.06))
	var f := 0.11
	_box(trim, Vector3(cx, cy + h * 0.5 - f * 0.5, z + 0.01), Vector3(w, f, 0.16))
	_box(trim, Vector3(cx, cy - h * 0.5 + f * 0.5, z + 0.01), Vector3(w, f, 0.16))
	_box(trim, Vector3(cx - w * 0.5 + f * 0.5, cy, z + 0.01), Vector3(f, h, 0.16))
	_box(trim, Vector3(cx + w * 0.5 - f * 0.5, cy, z + 0.01), Vector3(f, h, 0.16))
	for m in mullions:
		var mx := cx + (float(m) + 0.5) / float(mullions) * w - w * 0.5
		_box(trim, Vector3(mx, cy, z), Vector3(0.07, h - f, 0.12))
	_box(trim, Vector3(cx, cy + h * 0.18, z), Vector3(w - f, 0.06, 0.1))


func _build_ground_floor() -> void:
	var z := FRONT_Z - WALL_T * 0.5
	var win_w := 1.9
	var win_h := 2.25
	var sill := 0.95
	var half_inner := BAY_INNER_W * 0.5
	for i in BAYS:
		var cx := _bay_center(i)
		# Brick around the window opening.
		_box(brick, Vector3(cx, sill * 0.5, z), Vector3(BAY_INNER_W, sill, WALL_T))
		var head := sill + win_h
		_box(brick, Vector3(cx, (head + FLOOR_H) * 0.5, z), Vector3(BAY_INNER_W, FLOOR_H - head, WALL_T))
		var side := (BAY_INNER_W - win_w) * 0.5
		for sx in [-1.0, 1.0]:
			_box(brick, Vector3(cx + sx * (win_w * 0.5 + side * 0.5), sill + win_h * 0.5, z),
				Vector3(side, win_h, WALL_T))
		# Window.
		_window_at(cx, sill + win_h * 0.5, win_w, win_h, FRONT_Z - 0.04, 2)
		# White sill and lintel.
		_box(trim, Vector3(cx, sill - 0.05, FRONT_Z + 0.02), Vector3(win_w + 0.25, 0.12, 0.3))
		_box(trim, Vector3(cx, head + 0.07, FRONT_Z + 0.01), Vector3(win_w + 0.3, 0.15, 0.2))
		# Brick plinth strip at base.
		_box(trim, Vector3(cx, 0.16, FRONT_Z + 0.02), Vector3(BAY_INNER_W, 0.28, 0.16))
		# Keep dashes deterministic per bay.
		assert(half_inner > 0.0)


func _build_entrance_door() -> void:
	# Main entrance: white-framed double wooden door behind the porch, replacing
	# the central ground-floor windows.
	var z := FRONT_Z + 0.06
	# White surround.
	_box(trim, Vector3(0, 3.25, z - 0.02), Vector3(3.9, 0.3, 0.22))
	_box(trim, Vector3(-1.85, 1.55, z - 0.02), Vector3(0.3, 3.1, 0.22))
	_box(trim, Vector3(1.85, 1.55, z - 0.02), Vector3(0.3, 3.1, 0.22))
	_box(trim, Vector3(0, 0.08, z), Vector3(3.9, 0.16, 0.36))   # step/threshold
	# Two wooden door leaves with a seam and handles.
	_box(door, Vector3(-0.8, 1.55, z), Vector3(1.56, 2.95, 0.1))
	_box(door, Vector3(0.8, 1.55, z), Vector3(1.56, 2.95, 0.1))
	_box(trim, Vector3(0, 1.55, z + 0.02), Vector3(0.07, 2.95, 0.14))
	_box(trim, Vector3(0, 3.12, z + 0.02), Vector3(3.3, 0.12, 0.14))
	_box(trim, Vector3(0, 0.5, z + 0.02), Vector3(3.3, 0.12, 0.14))
	for sx in [-1.0, 1.0]:
		_box(trim, Vector3(sx * 0.76, 1.5, z + 0.08), Vector3(0.08, 0.42, 0.06))
		_box(trim, Vector3(sx * 0.76, 1.5, z + 0.1), Vector3(0.18, 0.05, 0.05))


func _railing(cx: float, y0: float, width: float) -> void:
	var z := FRONT_Z - 0.1
	_box(trim, Vector3(cx, y0 + 1.06, z), Vector3(width, 0.12, 0.16))
	_box(trim, Vector3(cx, y0 + 0.14, z), Vector3(width, 0.1, 0.12))
	var bars := 9
	for k in bars:
		var bx := cx - width * 0.5 + (float(k) + 0.5) * width / float(bars)
		_box(trim, Vector3(bx, y0 + 0.6, z), Vector3(0.065, 0.82, 0.07))
	# Middle horizontal rail.
	_box(trim, Vector3(cx, y0 + 0.62, z), Vector3(width, 0.05, 0.07))


func _build_veranda_floors() -> void:
	for f in [1, 2]:
		var y0 := float(f) * FLOOR_H
		var z := FRONT_Z - WALL_T * 0.5
		for i in BAYS:
			var cx := _bay_center(i)
			# White lintel beam under the slab band.
			_box(trim, Vector3(cx, y0 + 3.12, z + 0.01), Vector3(BAY_INNER_W, 0.34, WALL_T + 0.06))
			# White balustrade.
			_railing(cx, y0, BAY_INNER_W)
			# East end bays hold the staircase, visible from the street.
			if i >= BAYS - 2:
				continue
			# Veranda back wall: dark shadow, doorway in every third bay,
			# otherwise a pair of tall white-framed windows like the reference.
			_box(recess, Vector3(cx, y0 + 1.85, CORE_FRONT_Z + 0.03), Vector3(BAY_INNER_W, 3.5, 0.04))
			if i % 3 == 1:
				_window_at(cx, y0 + 1.5, 1.45, 2.6, CORE_FRONT_Z + 0.14, 1)
			else:
				_window_at(cx - 0.64, y0 + 2.0, 0.98, 2.15, CORE_FRONT_Z + 0.14, 1)
				_window_at(cx + 0.64, y0 + 2.0, 0.98, 2.15, CORE_FRONT_Z + 0.14, 1)



func _build_arched_floor() -> void:
	var y0 := float(FLOORS - 1) * FLOOR_H
	var z := FRONT_Z
	var r_in := BAY_INNER_W * 0.5
	var spring_y := y0 + 2.05
	var top_y := y0 + FLOOR_H
	for i in BAYS:
		var cx := _bay_center(i)
		# Brick spandrel above the arch: strips from the arch curve up to the slab.
		var segs := 18
		for s in segs:
			var t0 := float(s) / float(segs)
			var t1 := float(s + 1) / float(segs)
			var a0 := PI * t0
			var a1 := PI * t1
			# t=0 -> +x side; t=1 -> -x side
			var x0 := cx + r_in * cos(a0)
			var x1 := cx + r_in * cos(a1)
			var y_0 := spring_y + r_in * sin(a0)
			var y_1 := spring_y + r_in * sin(a1)
			_quad(brick,
				Vector3(x1, y_1, z), Vector3(x0, y_0, z),
				Vector3(x0, top_y, z), Vector3(x1, top_y, z), Vector3(0, 0, 1))
		# Side strips beside the arch.
		var side_w := (BAY_W - BAY_INNER_W) * 0.5
		for sx in [-1.0, 1.0]:
			_box(brick, Vector3(cx + sx * (BAY_INNER_W * 0.5 + side_w * 0.5), (spring_y + top_y) * 0.5, z - WALL_T * 0.5),
				Vector3(side_w, top_y - spring_y, WALL_T))
			_box(brick, Vector3(cx + sx * (BAY_INNER_W * 0.5 + side_w * 0.5), (y0 + spring_y) * 0.5, z - WALL_T * 0.5),
				Vector3(side_w, spring_y - y0, WALL_T))
		# White arch ring (front face + soffit + outer edge).
		_arch_ring(cx, spring_y, z, z - 0.36, r_in, r_in + 0.34, 20)
		# Keystone and impost blocks.
		_box(trim, Vector3(cx, spring_y + r_in + 0.06, z - 0.02), Vector3(0.4, 0.46, 0.42))
		for sx in [-1.0, 1.0]:
			_box(trim, Vector3(cx + sx * (r_in + 0.12), spring_y, z - 0.02), Vector3(0.34, 0.24, 0.46))
		# Balustrade.
		_railing(cx, y0, BAY_INNER_W)
		# Dark veranda interior with framed windows (or stairs at the east end).
		if i < BAYS - 2:
			_box(recess, Vector3(cx, y0 + 1.85, CORE_FRONT_Z + 0.03), Vector3(BAY_INNER_W, 3.5, 0.04))
			_window_at(cx - 0.64, y0 + 2.0, 0.98, 2.15, CORE_FRONT_Z + 0.14, 1)
			_window_at(cx + 0.64, y0 + 2.0, 0.98, 2.15, CORE_FRONT_Z + 0.14, 1)


func _arch_ring(cx: float, cy: float, z_front: float, z_back: float, r_in: float, r_out: float, segs: int) -> void:
	var zf := z_front + 0.05
	for s in segs:
		var a0 := PI * float(s) / float(segs)
		var a1 := PI * float(s + 1) / float(segs)
		var c0 := cos(a0); var s0 := sin(a0)
		var c1 := cos(a1); var s1 := sin(a1)

		var i0f := Vector3(cx + r_in * c0, cy + r_in * s0, zf)
		var i1f := Vector3(cx + r_in * c1, cy + r_in * s1, zf)
		var o0f := Vector3(cx + r_out * c0, cy + r_out * s0, zf)
		var o1f := Vector3(cx + r_out * c1, cy + r_out * s1, zf)

		# Front face (normal +Z), wound CCW viewed from +Z.
		_quad_uv(trim,
			i1f, i0f, o0f, o1f,
			Vector3(0, 0, 1), Vector3(0, 0, 1), Vector3(0, 0, 1), Vector3(0, 0, 1),
			Vector2(i1f.x, -i1f.y), Vector2(i0f.x, -i0f.y), Vector2(o0f.x, -o0f.y), Vector2(o1f.x, -o1f.y))

		# Soffit (inner curved reveal), normal points toward the arch centre.
		var z0b := z_back + 0.02
		var i0b := Vector3(cx + r_in * c0, cy + r_in * s0, z0b)
		var i1b := Vector3(cx + r_in * c1, cy + r_in * s1, z0b)
		var n0 := Vector3(-c0, -s0, 0)
		var n1 := Vector3(-c1, -s1, 0)
		_quad_uv(trim,
			i0b, i0f, i1f, i1b,
			n0, n0, n1, n1,
			Vector2(z0b, a0 * r_in), Vector2(zf, a0 * r_in), Vector2(zf, a1 * r_in), Vector2(z0b, a1 * r_in))

		# Outer edge.
		var o0b := Vector3(cx + r_out * c0, cy + r_out * s0, z0b)
		var o1b := Vector3(cx + r_out * c1, cy + r_out * s1, z0b)
		var on0 := Vector3(c0, s0, 0)
		var on1 := Vector3(c1, s1, 0)
		_quad_uv(trim,
			o1b, o1f, o0f, o0b,
			on1, on1, on0, on0,
			Vector2(z0b, a1 * r_out), Vector2(zf, a1 * r_out), Vector2(zf, a0 * r_out), Vector2(z0b, a0 * r_out))


func _build_roof() -> void:
	# Floor slabs / string courses: one white band at each floor line.
	for f in range(1, FLOORS):
		var y := float(f) * FLOOR_H
		_box(trim, Vector3(0, y - 0.12, 3.74), Vector3(L, 0.24, 1.68))
	# Roof deck.
	_box(trim, Vector3(0, TOTAL_H + 0.1, -0.1), Vector3(L + 0.4, 0.3, DEPTH + 0.6))
	# Cornice (stepped white moulding).
	_box(trim, Vector3(0, TOTAL_H + 0.28, 4.36), Vector3(L + 0.7, 0.26, 0.62))
	_box(trim, Vector3(0, TOTAL_H + 0.5, 4.34), Vector3(L + 0.4, 0.2, 0.5))
	# Brick parapet with white coping, front and back.
	for zside in [4.42, -4.42]:
		_box(brick, Vector3(0, TOTAL_H + 0.95, zside), Vector3(L + 0.3, 0.85, 0.3))
		_box(trim, Vector3(0, TOTAL_H + 1.42, zside), Vector3(L + 0.5, 0.12, 0.4))
	# Brick caps on the rooftop stair heads.
	for x in [-16.0, 14.0]:
		_box(brick, Vector3(x, TOTAL_H + 3.45, -1.4), Vector3(5.4, 0.46, 3.6))
		_box(trim, Vector3(x, TOTAL_H + 3.76, -1.4), Vector3(5.7, 0.16, 3.9))
	# Side parapets.
	for sx in [-1.0, 1.0]:
		_box(brick, Vector3(sx * (L * 0.5 + 0.0), TOTAL_H + 0.95, 0), Vector3(0.3, 0.85, DEPTH + 0.3))
		_box(trim, Vector3(sx * (L * 0.5 + 0.0), TOTAL_H + 1.42, 0), Vector3(0.4, 0.12, DEPTH + 0.5))


func _build_porch() -> void:
	# Pedimented entrance portico (white), as in the reference photos.
	var cx := 0.0
	_box(trim, Vector3(cx, 3.55, 6.0), Vector3(8.2, 0.32, 3.0))
	_box(trim, Vector3(cx, 3.80, 6.0), Vector3(8.8, 0.2, 3.4))
	# Columns with bases and capitals.
	for px in [-3.45, -1.15, 1.15, 3.45]:
		_box(trim, Vector3(cx + px, 1.72, 7.0), Vector3(0.42, 3.4, 0.42))
		_box(trim, Vector3(cx + px, 3.30, 7.0), Vector3(0.6, 0.22, 0.6))
		_box(trim, Vector3(cx + px, 0.16, 7.0), Vector3(0.58, 0.3, 0.58))
	# Entablature.
	_box(trim, Vector3(cx, 4.06, 6.15), Vector3(9.2, 0.3, 3.6))
	# Triangular pediment prism.
	var hw := 4.6
	var zb := 7.05
	var zf := 7.62
	var base_y := 4.21
	var apex_y := 5.42
	var af := Vector3(cx - hw, base_y, zf)
	var bf := Vector3(cx + hw, base_y, zf)
	var cf := Vector3(cx, apex_y, zf)
	var ab := Vector3(cx - hw, base_y, zb)
	var bb := Vector3(cx + hw, base_y, zb)
	var cb := Vector3(cx, apex_y, zb)
	_tri(trim, af, bf, cf, Vector3(0, 0, 1))
	_tri(trim, bb, ab, cb, Vector3(0, 0, -1))
	var nl := Vector3(-1.1, 4.3, 0).normalized()
	var nr := Vector3(1.1, 4.3, 0).normalized()
	_quad(trim, af, cf, cb, ab, nl)
	_quad(trim, bf, bb, cb, cf, nr)
	# Sign plaque in the tympanum.
	_box(recess, Vector3(cx, 4.62, zf + 0.02), Vector3(2.8, 0.58, 0.08))
	_box(trim, Vector3(cx, 4.62, zf + 0.01), Vector3(3.0, 0.72, 0.04))
	_box(recess, Vector3(cx, 4.62, zf + 0.04), Vector3(2.8, 0.58, 0.06))
	# Steps.
	for s in 3:
		_box(trim, Vector3(cx, 0.1 + float(s) * 0.18, 7.55 + float(s) * 0.34), Vector3(8.4, 0.36 - float(s) * 0.18, 0.5))


func _build_corner_pilasters() -> void:
	# White vertical strips framing both ends of the facade.
	for sx in [-1.0, 1.0]:
		_box(trim, Vector3(sx * (L * 0.5 - 0.32), TOTAL_H * 0.5, 4.54), Vector3(0.64, TOTAL_H, 0.12))
		_box(trim, Vector3(sx * (L * 0.5 - 0.32), TOTAL_H * 0.5, 2.86), Vector3(0.64, TOTAL_H, 0.12))


func _build_internal_stairs() -> void:
	# White staircase inside the east-end bay, visible through the open veranda
	# bays and top-floor arches (as in the Street View reference).
	var cx := _bay_center(BAYS - 1)
	var x_lo := cx - 1.35
	var x_hi := cx + 1.35
	var z_center := 3.62
	var width := 1.25
	var steps := 13
	for f in range(1, FLOORS):
		var y_floor := float(f) * FLOOR_H
		var step_h := FLOOR_H / float(steps)
		var step_d := (x_hi - x_lo) / float(steps)
		var dir := 1.0 if f % 2 == 1 else -1.0
		for k in steps:
			var x := x_lo + (float(k) + 0.5) * step_d if dir > 0.0 else x_hi - (float(k) + 0.5) * step_d
			var y := y_floor + float(k + 1) * step_h * 0.5
			_box(trim, Vector3(x, y, z_center), Vector3(step_d + 0.01, step_h, width))
		# Landing at the top of the flight.
		var x_land := x_hi + 0.05 if dir > 0.0 else x_lo - 0.05
		_box(trim, Vector3(x_land, y_floor + FLOOR_H - 0.1, z_center), Vector3(0.3, 0.2, width))
		# Central newel post.
		var x_mid := (x_lo + x_hi) * 0.5
		_box(trim, Vector3(x_mid, y_floor + FLOOR_H * 0.5, z_center), Vector3(0.14, FLOOR_H, 0.14))


func _add_sloped_rail(x: float, y_floor: float, z0: float, dir: float, rail_len: float, flight_run: float) -> void:
	# Build a thin box rotated around X so it follows the stair slope.
	var angle := atan2(FLOOR_H, flight_run) * dir
	var basis := Basis(Vector3(1, 0, 0), -angle)
	var cz := z0 + flight_run * 0.5
	var cy := y_floor + FLOOR_H * 0.5 + 0.95
	var c := Vector3(x, cy, cz)
	var hx := 0.05
	var hy := 0.06
	var hz := rail_len * 0.5
	var corners := [
		Vector3(-hx, -hy, -hz), Vector3(hx, -hy, -hz), Vector3(hx, hy, -hz), Vector3(-hx, hy, -hz),
		Vector3(-hx, -hy, hz), Vector3(hx, -hy, hz), Vector3(hx, hy, hz), Vector3(-hx, hy, hz),
	]
	var p := []
	for corner in corners:
		p.append(c + basis * corner)
	_quad(trim, p[0], p[1], p[2], p[3], basis * Vector3(0, 0, -1))
	_quad(trim, p[5], p[4], p[7], p[6], basis * Vector3(0, 0, 1))
	_quad(trim, p[4], p[0], p[3], p[7], basis * Vector3(-1, 0, 0))
	_quad(trim, p[1], p[5], p[6], p[2], basis * Vector3(1, 0, 0))
	_quad(trim, p[3], p[2], p[6], p[7], basis * Vector3(0, 1, 0))
	_quad(trim, p[4], p[5], p[1], p[0], basis * Vector3(0, -1, 0))


func _build_side_walls() -> void:
	# Close the veranda ends.
	for sx in [-1.0, 1.0]:
		_box(brick, Vector3(sx * (L * 0.5 - 0.15), (TOTAL_H + FLOOR_H) * 0.5, 3.7),
			Vector3(0.32, TOTAL_H - FLOOR_H, 1.75))


# ---------------------------------------------------------------- scene

func _make_mesh(st: SurfaceTool, mat: Material, node_name: String, parent: Node) -> MeshInstance3D:
	var mesh := st.commit()
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = mesh
	mi.material_override = mat
	parent.add_child(mi)
	return mi


func _assign_owner(node: Node, owner: Node) -> void:
	for child in node.get_children():
		child.owner = owner
		_assign_owner(child, owner)


func _save_scene() -> void:
	var root := StaticBody3D.new()
	root.name = "AcademicBuilding"
	root.collision_layer = 1
	root.collision_mask = 1

	_make_mesh(brick, brick_material, "BrickWork", root)
	_make_mesh(trim, trim_material, "Trims", root)
	_make_mesh(glass, glass_material, "Windows", root)
	_make_mesh(recess, recess_material, "Recess", root)
	_make_mesh(door, door_material, "Door", root)

	# Named roof features (kept as separate nodes for clarity).
	for entry in [["StairBoxL", -16.0], ["StairBoxR", 14.0]]:
		var box := BoxMesh.new()
		box.size = Vector3(5.2, 2.7, 3.4)
		var mi := MeshInstance3D.new()
		mi.name = entry[0]
		mi.mesh = box
		mi.material_override = trim_material
		mi.position = Vector3(entry[1], TOTAL_H + 1.86, -1.4)
		root.add_child(mi)

	# Collision.
	var shape := BoxShape3D.new()
	shape.size = Vector3(L, TOTAL_H + 2.0, DEPTH)
	var col := CollisionShape3D.new()
	col.name = "CollisionShape3D"
	col.shape = shape
	col.position = Vector3(0, (TOTAL_H + 2.0) * 0.5, 0)
	root.add_child(col)

	var marker := Marker3D.new()
	marker.name = "EntranceMarker"
	marker.position = Vector3(0, 0, 9.5)
	root.add_child(marker)

	_assign_owner(root, root)

	var packed := PackedScene.new()
	var err := packed.pack(root)
	if err != OK:
		push_error("pack failed: %s" % err)
		quit(1)
		return
	err = ResourceSaver.save(packed, "res://scenes/environment/landmarks/academic_building.tscn")
	if err != OK:
		push_error("save failed: %s" % err)
		quit(1)
		return
	print("saved academic_building.tscn")
	quit(0)
