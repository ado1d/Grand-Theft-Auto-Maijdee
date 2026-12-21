extends Node
class_name LODManager

# LOD (Level of Detail) Manager
# Switches between high and low detail models based on distance from player

@export var lod_distances: Array = [50.0, 150.0, 300.0]  # High, Medium, Low, Culled
@export var player_node_path: NodePath = ""

var player: Node3D = null
var lod_groups: Array = []  # Array of {high: MeshInstance3D, medium: MeshInstance3D, low: MeshInstance3D}

func _ready() -> void:
	if player_node_path:
		player = get_node_or_null(player_node_path)

func _process(delta: float) -> void:
	if not player:
		return
	
	for group in lod_groups:
		_update_lod_group(group)

func _update_lod_group(group: Dictionary) -> void:
	var dist = player.global_position.distance_to(group.high.global_position)
	
	if dist < lod_distances[0]:
		# High detail
		group.high.visible = true
		if group.medium: group.medium.visible = false
		if group.low: group.low.visible = false
	elif dist < lod_distances[1]:
		# Medium detail
		group.high.visible = false
		if group.medium: group.medium.visible = true
		if group.low: group.low.visible = false
	elif dist < lod_distances[2]:
		# Low detail
		group.high.visible = false
		if group.medium: group.medium.visible = false
		if group.low: group.low.visible = true
	else:
		# Culled
		group.high.visible = false
		if group.medium: group.medium.visible = false
		if group.low: group.low.visible = false

func register_lod_group(high: MeshInstance3D, medium: MeshInstance3D = null, low: MeshInstance3D = null) -> void:
	lod_groups.append({
		"high": high,
		"medium": medium,
		"low": low
	})

func unregister_lod_group(high: MeshInstance3D) -> void:
	for i in range(lod_groups.size()):
		if lod_groups[i].high == high:
			lod_groups.remove_at(i)
			break
