extends Node3D
class_name GltfCharacter

# Plays an imported rigged humanoid (GLB), normalizes height, swaps clothing
# variants deterministically and switches between Walk / Idle based on speed.
# Hides the procedural "Visuals" fallback when a model is present.

@export var target_height: float = 1.78
@export var facing_degrees: float = 0.0
@export var idle_speed_threshold: float = 0.15
@export var variants: Array = []

var _anim: AnimationPlayer = null
var _body: CharacterBody3D = null
var _current_clip: String = ""

func _ready() -> void:
	_body = get_parent() as CharacterBody3D

	# Hide the procedural humanoid fallback now that a real model exists.
	var parent := get_parent()
	if parent:
		var fallback := parent.get_node_or_null("Visuals")
		if fallback:
			fallback.visible = false

	rotation_degrees.y = facing_degrees
	_apply_variant()
	_normalize_height()

	_anim = _find_animation_player(self)
	if _anim:
		for clip in _anim.get_animation_list():
			var loop_anim := _anim.get_animation(clip)
			if loop_anim:
				loop_anim.loop_mode = Animation.LOOP_LINEAR
		_play("Idle")

func _apply_variant() -> void:
	if variants.is_empty():
		return
	var seed_name := "character"
	if _body:
		seed_name = str(_body.name)
	var idx: int = abs(seed_name.hash()) % variants.size()
	var chosen = variants[idx]
	if chosen == null or not (chosen is PackedScene):
		return

	var old := get_node_or_null("Model")
	if old:
		remove_child(old)
		old.free()

	var inst: Node = (chosen as PackedScene).instantiate()
	inst.name = "Model"
	add_child(inst)

func _play(clip_name: String) -> void:
	if _anim == null or _current_clip == clip_name:
		return
	if _anim.has_animation(clip_name):
		_anim.play(clip_name, 0.25)
		_current_clip = clip_name

func _process(_delta: float) -> void:
	if _anim == null or _body == null:
		return
	var speed := Vector3(_body.velocity.x, 0.0, _body.velocity.z).length()
	if speed < idle_speed_threshold:
		_play("Idle")
		_anim.speed_scale = 1.0
	else:
		_play("Walk")
		_anim.speed_scale = clamp(speed / 3.0, 0.6, 1.6)

func _find_animation_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node
	for child in node.get_children():
		var found := _find_animation_player(child)
		if found:
			return found
	return null

func _normalize_height() -> void:
	var merged := AABB()
	var has_box := false
	for mi in _collect_meshes(self):
		var box: AABB = mi.get_aabb()
		if not has_box:
			merged = box
			has_box = true
		else:
			merged = merged.merge(box)

	if not has_box or merged.size.y <= 0.01:
		return

	var s: float = target_height / merged.size.y
	scale = Vector3(s, s, s)
	position.y = -merged.position.y * s

func _collect_meshes(node: Node) -> Array:
	var out: Array = []
	for child in node.get_children():
		if child is MeshInstance3D:
			out.append(child)
		out.append_array(_collect_meshes(child))
	return out
