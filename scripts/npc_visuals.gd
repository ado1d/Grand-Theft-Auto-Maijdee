extends Node3D
class_name NpcVisuals

# Procedural low-poly humanoid visuals for NPCs.
# - Deterministic colour palette per NPC (shirt / trousers / skin)
# - Procedural walk cycle driven by the CharacterBody3D velocity
# - Police NPCs get navy uniforms

@export var walk_cycle_speed: float = 9.0
@export var arm_swing: float = 0.6
@export var leg_swing: float = 0.85
@export var bob_height: float = 0.04

var _body: CharacterBody3D = null
var _torso: MeshInstance3D = null
var _head: MeshInstance3D = null
var _arm_l: Node3D = null
var _arm_r: Node3D = null
var _leg_l: Node3D = null
var _leg_r: Node3D = null

var _phase: float = 0.0
var _base_y: float = 0.0

func _ready() -> void:
	_body = get_parent() as CharacterBody3D
	_torso = get_node_or_null("Torso") as MeshInstance3D
	_head = get_node_or_null("Head") as MeshInstance3D
	_arm_l = get_node_or_null("ArmL")
	_arm_r = get_node_or_null("ArmR")
	_leg_l = get_node_or_null("LegL")
	_leg_r = get_node_or_null("LegR")
	_base_y = position.y
	_apply_palette()

func _apply_palette() -> void:
	var name_seed: int = 0
	if _body:
		name_seed = abs(str(_body.name).hash())

	var skins: Array = [
		Color(0.55, 0.38, 0.27),
		Color(0.47, 0.32, 0.22),
		Color(0.38, 0.26, 0.18),
		Color(0.62, 0.45, 0.33),
	]
	var shirts: Array = [
		Color(0.92, 0.92, 0.88),
		Color(0.26, 0.46, 0.62),
		Color(0.16, 0.42, 0.38),
		Color(0.55, 0.18, 0.20),
		Color(0.45, 0.47, 0.28),
		Color(0.72, 0.56, 0.18),
		Color(0.35, 0.35, 0.37),
		Color(0.62, 0.30, 0.42),
	]
	var trousers: Array = [
		Color(0.16, 0.17, 0.20),
		Color(0.13, 0.19, 0.32),
		Color(0.42, 0.38, 0.28),
		Color(0.10, 0.10, 0.11),
	]

	var skin: Color = skins[name_seed % skins.size()]
	var shirt: Color = shirts[(name_seed / 3) % shirts.size()]
	var pants: Color = trousers[(name_seed / 7) % trousers.size()]

	# Police uniforms
	if _body and "police" in str(_body.name).to_lower():
		shirt = Color(0.14, 0.20, 0.38)
		pants = Color(0.08, 0.09, 0.12)

	_set_material(_torso, shirt)
	_set_material(_head, skin)
	for arm in [_arm_l, _arm_r]:
		if arm:
			for child in arm.get_children():
				if child is MeshInstance3D:
					_set_material(child, shirt)
	for leg in [_leg_l, _leg_r]:
		if leg:
			for child in leg.get_children():
				if child is MeshInstance3D:
					_set_material(child, pants)

func _set_material(mi: MeshInstance3D, color: Color) -> void:
	if mi == null:
		return
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.85
	mat.metallic = 0.0
	mi.material_override = mat

func _process(delta: float) -> void:
	if _body == null:
		return

	var horiz_speed := Vector3(_body.velocity.x, 0.0, _body.velocity.z).length()
	var moving := horiz_speed > 0.15

	if moving:
		_phase += delta * walk_cycle_speed * clamp(horiz_speed / 3.0, 0.7, 1.6)
	else:
		_phase = lerp(_phase, 0.0, min(1.0, delta * 6.0))

	var swing := sin(_phase)
	var amp: float = clamp(horiz_speed / 3.0, 0.0, 1.0)
	var ease: float = min(1.0, delta * 10.0)

	if moving:
		if _leg_l: _leg_l.rotation.x = swing * leg_swing * amp
		if _leg_r: _leg_r.rotation.x = -swing * leg_swing * amp
		if _arm_l: _arm_l.rotation.x = -swing * arm_swing * amp
		if _arm_r: _arm_r.rotation.x = swing * arm_swing * amp
		position.y = _base_y + abs(sin(_phase * 2.0)) * bob_height
	else:
		for limb in [_leg_l, _leg_r, _arm_l, _arm_r]:
			if limb:
				limb.rotation.x = lerp(limb.rotation.x, 0.0, ease)
		position.y = lerp(position.y, _base_y, ease)
