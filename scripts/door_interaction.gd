extends Area3D
class_name DoorTeleporter

# Teleports the player between a building entrance and its interior.
# - `use_relative` teleports to this trigger's position + `relative_offset`
#   (so a whole building + interior placed as one scene works anywhere).
# - `return_to_entry` sends the player back to the last door they entered
#   (interior exits use this).

@export var target_position: Vector3 = Vector3.ZERO
@export var cooldown_seconds: float = 1.0
@export var use_relative: bool = false
@export var relative_offset: Vector3 = Vector3.ZERO
@export var return_to_entry: bool = false

static var last_entry_position: Vector3 = Vector3.ZERO
static var last_entry_trigger: Vector3 = Vector3.ZERO
static var has_entry_position: bool = false

var _cooldown: float = 0.0

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _process(delta: float) -> void:
	if _cooldown > 0.0:
		_cooldown -= delta

func _on_body_entered(body: Node3D) -> void:
	if _cooldown > 0.0:
		return
	if not (body is PlayerController):
		return
	if return_to_entry:
		if not has_entry_position:
			return
		# Step back out of the entrance trigger so it cannot immediately re-fire.
		var back := last_entry_position
		var away := Vector3(back.x - last_entry_trigger.x, 0.0, back.z - last_entry_trigger.z)
		if away.length() < 0.05:
			away = Vector3(0.0, 0.0, 1.0)
		back += away.normalized() * 1.2
		body.global_position = back + Vector3(0.0, 0.2, 0.0)
	else:
		last_entry_position = body.global_position
		last_entry_trigger = global_position
		has_entry_position = true
		if use_relative:
			body.global_position = global_position + relative_offset
		else:
			body.global_position = target_position
	_cooldown = cooldown_seconds
