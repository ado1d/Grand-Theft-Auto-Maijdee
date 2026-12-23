extends Area3D
class_name DoorTeleporter

# Teleports the player to target_position when they walk into the trigger.
# Used for enterable landmark interiors (entrance) and their exits.

@export var target_position: Vector3 = Vector3.ZERO
@export var cooldown_seconds: float = 1.0

var _cooldown: float = 0.0

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _process(delta: float) -> void:
	if _cooldown > 0.0:
		_cooldown -= delta

func _on_body_entered(body: Node3D) -> void:
	if _cooldown > 0.0:
		return
	if body is PlayerController:
		body.global_position = target_position
		_cooldown = cooldown_seconds
