extends Node
class_name NpcRoutineScheduler

# NPC daily routines (Phase 4)
# Schedules NPC activities from the WorldTime day/night cycle:
# market vendors work during the day, pedestrians walk and return home at night.

@export var npc_data: Array = NpcData.SAMPLE_NPCS

var world_time: WorldTime = null
var npcs: Array = []
var npc_types: Array = []

func _ready() -> void:
	world_time = get_node_or_null("/root/Main/WorldTime") as WorldTime
	_spawn_npcs()
	_update_routines()

func _process(delta: float) -> void:
	_update_routines()

func _spawn_npcs() -> void:
	for data in npc_data:
		var npc: Node = NpcData.create_instance(data)
		var parent: Node = self
		if data.get("type", "") == "police":
			var police_root = get_node_or_null("/root/Main/PolicePatrol")
			if police_root:
				parent = police_root
		parent.add_child(npc)
		if npc is NpcBase:
			var base_npc = npc as NpcBase
			base_npc.set_global_position(data.get("position", Vector3.ZERO))
			base_npc.set_waypoint(data.get("position", Vector3.ZERO))
		if data.get("type", "") == "shopkeeper":
			var shop_root = get_node_or_null("/root/Main/ShopInteraction")
			if shop_root:
				(shop_root as ShopInteraction).register_shopkeeper(npc)
		npcs.append(npc)
		npc_types.append(data.get("type", "pedestrian"))
		if data.has("patrol_route"):
			var patrol_root = get_node_or_null("/root/Main/PolicePatrol")
			if patrol_root:
				(patrol_root as PolicePatrol).assign_route(npc, data.get("patrol_route"))

func schedule_routine(npc: Node, hour: float, npc_type: String) -> void:
	if not (npc is NpcBase):
		return
	var base_npc = npc as NpcBase
	if hour < 6.0 or hour > 18.0:
		base_npc.set_returning()
	elif hour >= 8.0 and hour < 18.0:
		if npc_type == "shopkeeper":
			base_npc.set_working()
		else:
			base_npc.set_walking()
	else:
		base_npc.set_walking()

func _update_routines() -> void:
	if world_time == null:
		return
	var hour: float = world_time.get_time_of_day()
	for i in npcs.size():
		schedule_routine(npcs[i], hour, npc_types[i])
