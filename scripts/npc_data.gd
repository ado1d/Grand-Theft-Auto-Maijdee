extends RefCounted
class_name NpcData

# Sample NPC data for Phase 4 (Living City)

const NPC_SCENE: PackedScene = preload("res://scenes/npc/npc.tscn")

const SAMPLE_NPCS: Array = [
	{ "id": "ped1", "type": "pedestrian", "position": Vector3(4, 0, 4) },
	{ "id": "ped2", "type": "pedestrian", "position": Vector3(6, 0, -2) },
	{ "id": "shop1", "type": "shopkeeper", "position": Vector3(3, 0, 3) },
	{ "id": "shop2", "type": "shopkeeper", "position": Vector3(-4, 0, -4) },
	{ "id": "police1", "type": "police", "position": Vector3(-6, 0, 6), "patrol_route": [Vector3(-8, 0, 8), Vector3(-2, 0, -2), Vector3(0, 0, 0), Vector3(2, 0, 2), Vector3(-8, 0, 8)] },
	{ "id": "police2", "type": "police", "position": Vector3(8, 0, -8), "patrol_route": [Vector3(6, 0, -8), Vector3(2, 0, 2), Vector3(0, 0, 0), Vector3(-2, 0, -2), Vector3(6, 0, -8)] },
]

static func create_instance(data: Dictionary) -> Node:
	var npc: Node = NPC_SCENE.instantiate()
	npc.name = data.get("id", "Npc")
	return npc
