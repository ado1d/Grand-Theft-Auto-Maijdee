extends Node3D
## Builds a realistic broadleaf tree at runtime: a tapered trunk with spreading
## branches (single merged mesh) plus a dense canopy of alpha-scissored leaf
## cards rendered through one MultiMesh draw call.
##
## Each tree instance gets its own deterministic seed so the row of trees along
## Shaheed Minar Road does not look cloned.

@export var seed_value: int = 1
@export var leaf_count: int = 560
@export var canopy_scale: float = 1.0

const BARK_MATERIAL := preload("res://assets/materials/bark.tres")
const LEAF_MATERIAL := preload("res://shaders/foliage.tres")

# Overlapping ellipsoid lobes that give the crown a wide, slightly flat mango-tree silhouette.
const LOBES := [
	{"c": Vector3(0.0, 5.7, 0.0), "r": Vector3(3.1, 1.95, 3.1)},
	{"c": Vector3(2.1, 4.9, 0.6), "r": Vector3(2.0, 1.55, 2.0)},
	{"c": Vector3(-2.0, 4.8, -0.4), "r": Vector3(2.0, 1.55, 2.0)},
	{"c": Vector3(0.2, 5.1, -2.0), "r": Vector3(1.9, 1.5, 1.9)},
	{"c": Vector3(-0.3, 5.0, 2.0), "r": Vector3(1.9, 1.5, 1.9)},
	{"c": Vector3(0.7, 6.6, 0.3), "r": Vector3(1.7, 1.35, 1.7)},
]

var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.seed = seed_value
	_build_wood()
	_build_canopy()


func _build_wood() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	# Trunk: flared base, then a slightly leaning main stem.
	var base := Vector3.ZERO
	var fork := Vector3(0.12, 3.25, -0.05)
	_add_tube(st, base, Vector3(0.04, 0.55, -0.02), 0.62, 0.42, 12)
	_add_tube(st, Vector3(0.04, 0.55, -0.02), Vector3(0.08, 2.0, -0.03), 0.42, 0.32, 12)
	_add_tube(st, Vector3(0.08, 2.0, -0.03), fork, 0.32, 0.24, 12)

	# Main limbs fan out into the canopy.
	var limb_count := 6
	for i in limb_count:
		var ang := TAU * float(i) / limb_count + _rng.randf_range(-0.25, 0.25)
		var spread := _rng.randf_range(0.9, 1.3)
		var start := Vector3(0.1, _rng.randf_range(2.5, 3.3), -0.03)
		var end := start + Vector3(cos(ang) * spread * 1.7, _rng.randf_range(1.2, 2.3), sin(ang) * spread * 1.7)
		_add_tube(st, start, end, 0.17, 0.055, 8)

		# Secondary twigs reaching toward neighbouring lobes.
		for j in 2:
			var t := _rng.randf_range(0.35, 0.7)
			var mid := start.lerp(end, t)
			var twig_ang := ang + _rng.randf_range(-0.9, 0.9) + (0.5 if j == 0 else -0.5)
			var twig_len := _rng.randf_range(0.9, 1.5)
			var twig_end := mid + Vector3(cos(twig_ang) * twig_len, _rng.randf_range(0.15, 0.9), sin(twig_ang) * twig_len)
			_add_tube(st, mid, twig_end, 0.075, 0.028, 6)

	var wood := st.commit()
	var mi := MeshInstance3D.new()
	mi.name = "Wood"
	mi.mesh = wood
	mi.material_override = BARK_MATERIAL
	add_child(mi)


func _add_tube(st: SurfaceTool, p0: Vector3, p1: Vector3, r0: float, r1: float, segs: int) -> void:
	var axis := p1 - p0
	var length := axis.length()
	if length < 0.001:
		return
	var dir := axis / length
	var ref := Vector3.UP if absf(dir.y) < 0.92 else Vector3.RIGHT
	var u := dir.cross(ref).normalized()
	var v := dir.cross(u).normalized()

	for i in segs:
		var a0 := TAU * float(i) / segs
		var a1 := TAU * float(i + 1) / segs
		var n0 := u * cos(a0) + v * sin(a0)
		var n1 := u * cos(a1) + v * sin(a1)

		var a := p0 + n0 * r0
		var b := p0 + n1 * r0
		var c := p1 + n1 * r1
		var d := p1 + n0 * r1

		st.set_normal(n0)
		st.set_uv(Vector2(float(i) / segs * 2.0, 0.0))
		st.add_vertex(a)
		st.set_normal(n1)
		st.set_uv(Vector2(float(i + 1) / segs * 2.0, 0.0))
		st.add_vertex(b)
		st.set_normal(n1)
		st.set_uv(Vector2(float(i + 1) / segs * 2.0, length * 0.4))
		st.add_vertex(c)

		st.set_normal(n0)
		st.set_uv(Vector2(float(i) / segs * 2.0, 0.0))
		st.add_vertex(a)
		st.set_normal(n1)
		st.set_uv(Vector2(float(i + 1) / segs * 2.0, length * 0.4))
		st.add_vertex(c)
		st.set_normal(n0)
		st.set_uv(Vector2(float(i) / segs * 2.0, length * 0.4))
		st.add_vertex(d)


func _build_canopy() -> void:
	var quad := QuadMesh.new()
	quad.size = Vector2(1, 1)

	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = quad
	mm.instance_count = leaf_count

	# Pick lobes proportionally to their footprint so big lobes get more leaves.
	var weights: Array[float] = []
	var total := 0.0
	for lobe in LOBES:
		var r: Vector3 = lobe["r"]
		var w := r.x * r.z
		weights.append(w)
		total += w

	for i in leaf_count:
		var pick := _rng.randf() * total
		var lobe_index := 0
		for k in weights.size():
			pick -= weights[k]
			if pick <= 0.0:
				lobe_index = k
				break
		var lobe: Dictionary = LOBES[lobe_index]
		var center: Vector3 = lobe["c"]
		var radii: Vector3 = lobe["r"]

		# Point on (or just inside) the lobe surface.
		var dir := _random_unit()
		var depth := _rng.randf_range(0.72, 1.04)
		var pos := center + Vector3(dir.x * radii.x, dir.y * radii.y, dir.z * radii.z) * depth

		# Face roughly outward, with plenty of sideways scatter for volume.
		var facing := (dir + Vector3(
			_rng.randf_range(-0.85, 0.85),
			_rng.randf_range(-0.55, 0.55),
			_rng.randf_range(-0.85, 0.85))).normalized()

		var up := Vector3.UP if absf(facing.y) < 0.92 else Vector3.RIGHT
		var x_axis := up.cross(facing).normalized()
		var y_axis := facing.cross(x_axis).normalized()
		var basis := Basis(x_axis, y_axis, facing)
		basis = basis.rotated(facing, _rng.randf_range(0.0, TAU))

		var s := _rng.randf_range(1.1, 1.65) * canopy_scale
		basis = basis.scaled(Vector3(s, s, s))
		mm.set_instance_transform(i, Transform3D(basis, pos))

		# Colour: inner leaves darker, outer leaves brighter and slightly varied.
		var shade := lerpf(0.62, 1.14, clampf((depth - 0.72) / 0.32, 0.0, 1.0))
		# Sun-bleached tops, darker undersides.
		shade *= lerpf(0.82, 1.14, clampf((pos.y - 4.0) / 3.2, 0.0, 1.0))
		var warm := _rng.randf_range(0.92, 1.12)
		mm.set_instance_color(i, Color(shade * warm, shade * _rng.randf_range(0.94, 1.04), shade * 0.92, 1.0))

	var mmi := MultiMeshInstance3D.new()
	mmi.name = "Canopy"
	mmi.multimesh = mm
	mmi.material_override = LEAF_MATERIAL
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	add_child(mmi)


func _random_unit() -> Vector3:
	var z := _rng.randf_range(-1.0, 1.0)
	var a := _rng.randf_range(0.0, TAU)
	var r := sqrt(maxf(0.0, 1.0 - z * z))
	return Vector3(r * cos(a), z, r * sin(a))
