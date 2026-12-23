extends Node3D
class_name NpcVisuals

# Textured low-poly humanoid visuals for NPCs and the player.
# - Rounded capsule torso, tapered cylinder limbs, hands, shoes, hair, eyes
# - Deterministic per-NPC tint over shared fabric/skin/hair textures
# - Procedural walk cycle driven by the CharacterBody3D velocity

const FABRIC_BASE: StandardMaterial3D = preload("res://assets/materials/fabric_white.tres")
const TROUSER_BASE: StandardMaterial3D = preload("res://assets/materials/fabric_dark.tres")
const SKIN_BASE: StandardMaterial3D = preload("res://assets/materials/skin.tres")
const HAIR_BASE: StandardMaterial3D = preload("res://assets/materials/hair.tres")

@export var walk_cycle_speed: float = 9.0
@export var arm_swing: float = 0.6
@export var leg_swing: float = 0.85
@export var bob_height: float = 0.04

var _body: CharacterBody3D = null
var _torso: MeshInstance3D = null
var _head: MeshInstance3D = null
var _hair: MeshInstance3D = null
var _collar: MeshInstance3D = null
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
	_hair = get_node_or_null("Hair") as MeshInstance3D
	_collar = get_node_or_null("Collar") as MeshInstance3D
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
		Color(0.86, 0.72, 0.62),
		Color(0.78, 0.62, 0.5),
		Color(0.66, 0.5, 0.38),
		Color(0.9, 0.78, 0.68),
	]
	var shirts: Array = [
		Color(0.94, 0.94, 0.92),  # white panjabi
		Color(0.32, 0.52, 0.72),  # blue
		Color(0.2, 0.5, 0.46),    # teal
		Color(0.62, 0.24, 0.26),  # maroon
		Color(0.5, 0.52, 0.32),   # olive
		Color(0.78, 0.62, 0.22),  # mustard
		Color(0.42, 0.42, 0.44),  # grey
		Color(0.7, 0.36, 0.48),   # pink
	]
	var trousers: Array = [
		Color(0.2, 0.21, 0.24),
		Color(0.16, 0.22, 0.36),
		Color(0.46, 0.42, 0.32),
		Color(0.12, 0.12, 0.13),
	]
	var hair_colors: Array = [
		Color(0.1, 0.09, 0.09),
		Color(0.16, 0.12, 0.1),
		Color(0.3, 0.3, 0.32),
	]

	var skin: Color = skins[name_seed % skins.size()]
	var shirt: Color = shirts[(name_seed / 3) % shirts.size()]
	var pants: Color = trousers[(name_seed / 7) % trousers.size()]
	var hair_color: Color = hair_colors[(name_seed / 11) % hair_colors.size()]

	# Police uniforms
	if _body and "police" in str(_body.name).to_lower():
		shirt = Color(0.18, 0.24, 0.42)
		pants = Color(0.1, 0.11, 0.14)

	var shirt_mat := _tint(FABRIC_BASE, shirt)
	var pants_mat := _tint(TROUSER_BASE, pants)
	var skin_mat := _tint(SKIN_BASE, skin)
	var hair_mat := _tint(HAIR_BASE, hair_color)
	var shoe_mat := _tint(TROUSER_BASE, Color(0.07, 0.07, 0.08))
	var eye_mat := StandardMaterial3D.new()
	eye_mat.albedo_color = Color(0.05, 0.05, 0.06)
	eye_mat.roughness = 0.4

	_assign(_torso, shirt_mat)
	_assign(_collar, _tint(FABRIC_BASE, shirt.lightened(0.06)))
	_assign(_head, skin_mat)
	_assign(_hair, hair_mat)

	for arm in [_arm_l, _arm_r]:
		if arm == null:
			continue
		for child in arm.get_children():
			if child is MeshInstance3D:
				if child.name.begins_with("Hand"):
					_assign(child, skin_mat)
				else:
					_assign(child, shirt_mat)

	for leg in [_leg_l, _leg_r]:
		if leg == null:
			continue
		for child in leg.get_children():
			if child is MeshInstance3D:
				if child.name.begins_with("Shoe"):
					_assign(child, shoe_mat)
				else:
					_assign(child, pants_mat)

	if _head:
		for eye_name in ["EyeL", "EyeR"]:
			var eye = _head.get_node_or_null(eye_name) as MeshInstance3D
			_assign(eye, eye_mat)

func _tint(base: StandardMaterial3D, color: Color) -> StandardMaterial3D:
	var mat: StandardMaterial3D = base.duplicate()
	mat.albedo_color = Color(color.r, color.g, color.b, 1.0)
	return mat

func _assign(mi: MeshInstance3D, mat: Material) -> void:
	if mi:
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
