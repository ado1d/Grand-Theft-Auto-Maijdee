extends Node
class_name PolicePatrol

# Police patrols (Phase 4)
# Police NPCs follow predefined patrol routes (waypoint loops).

var police: Array = []
var routes: Dictionary = {}
var route_indices: Dictionary = {}

func _ready() -> void:
	_collect_police()

func _collect_police() -> void:
	for child in get_children():
		if child is NpcBase and not police.has(child):
			police.append(child)

func assign_route(npc: Node, route: Array) -> void:
	routes[npc.name] = route
	route_indices[npc.name] = 0

func update(delta: float) -> void:
	_collect_police()
	for npc in police:
		if not (npc is NpcBase) or not (npc as NpcBase).is_alive:
			continue
		var route: Array = routes.get(npc.name, [])
		if route.is_empty():
			continue
		var index: int = route_indices.get(npc.name, 0)
		var node: Node3D = npc as Node3D
		if node == null:
			continue
		var target: Vector3 = route[index]
		if node.global_position.distance_to(target) < 1.0:
			index = (index + 1) % route.size()
			route_indices[npc.name] = index
			target = route[index]
		var direction: Vector3 = node.global_position.direction_to(target)
		node.global_position = node.global_position + direction * 0.5 * delta

func _process(delta: float) -> void:
	update(delta)
