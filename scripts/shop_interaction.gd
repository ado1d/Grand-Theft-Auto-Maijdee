extends Node
class_name ShopInteraction

# Shop interactions (Phase 4)
# Shopkeepers (PedestrianAI instances) respond to the player interact action,
# and market stalls expose an interact() method for the player raycast.

var shopkeepers: Array = []
var input_handler: InputHandler = null

func _ready() -> void:
	input_handler = get_node("/root/InputHandler")

func _process(delta: float) -> void:
	if input_handler.is_action_just_pressed("interact"):
		_check_nearby_shopkeepers()
		check_nearby_stalls()

func register_shopkeeper(npc: Node) -> void:
	if not shopkeepers.has(npc):
		shopkeepers.append(npc)

func _check_nearby_shopkeepers() -> void:
	for npc in shopkeepers:
		if npc is PedestrianAI and npc.is_alive and not npc.is_talking():
			var player = get_node_or_null("/root/Main/Player") as Node3D
			if player and player.global_position.distance_to(npc.global_position) < 2.0:
				npc.interact()

func check_nearby_stalls() -> void:
	for child in get_children():
		if child.has_method("interact"):
			child.interact()
