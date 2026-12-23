extends Node3D
class_name GltfCharacter

# Plays an imported rigged humanoid (GLB) and normalizes its height.
# Hides the procedural "Visuals" fallback when the model is present.

@export var target_height: float = 1.78
@export var facing_degrees: float = 0.0
@export var idle_speed_threshold: float = 0.15

var _anim: AnimationPlayer = null
var _body: CharacterBody3D = null

func _ready() -> void:
	_body = get_parent() as CharacterBody3D

	# Hide the procedural humanoid fallback now that a real model exists.
	var parent := get_parent()
	if parent:
		var fallback := parent.get_node_or_null("Visuals")
		if fallback:
			fallback.visible = false

	rotation_degrees.y = facing_degrees
	_normalize_height()

	_anim = _find_animation_player(self)
	if _anim:
		var clips := _anim.get_animation_list()
		if clips.size() > 0:
			var clip_name: String = String(clips[0])
			var anim := _anim.get_animation(clip_name)
			if anim:
				anim.loop_mode = Animation.LOOP_LINEAR
			_anim.play(clip_name)
			_anim.speed_scale = 1.0

func _process(_delta: float) -> void:
	if _anim == null or _body == null:
		return
	var speed := Vector3(_body.velocity.x, 0.0, _body.velocity.z).length()
	if speed < idle_speed_threshold:
		_anim.speed_scale = 0.0
		_anim.seek(0.0, true)
	else:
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
