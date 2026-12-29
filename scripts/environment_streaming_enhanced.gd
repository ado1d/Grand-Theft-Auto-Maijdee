extends Node
class_name EnvironmentStreaming

# Enhanced Chunk-Based Environment Streaming Manager
# Loads/unloads environment chunks around the player for memory efficiency

@export var chunk_size: float = 100.0
@export var load_distance: float = 200.0
@export var unload_distance: float = 300.0
@export var max_chunks: int = 9  # 3x3 grid around player

## Area reserved for the hand-built Shaheed Minar Road landmark (x, z, w, h).
## Streamed city chunks must not spawn here or they overlap its buildings/road.
const LANDMARK_BOX := Rect2(-45, -30, 205, 115)

var chunks: Dictionary = {}
var player_position: Vector3 = Vector3.ZERO
var _chunk_scenes: Dictionary = {}  # chunk_key -> PackedScene instance

func _ready() -> void:
	# Pre-register chunk scene templates
	_chunk_scenes["residential"] = preload("res://scenes/environment/chunks/residential_chunk.tscn")
	_chunk_scenes["commercial"] = preload("res://scenes/environment/chunks/commercial_chunk.tscn")
	_chunk_scenes["institutional"] = preload("res://scenes/environment/chunks/institutional_chunk.tscn")
	_chunk_scenes["city_center"] = preload("res://scenes/environment/zone/city_center.tscn")
	_chunk_scenes["outskirts"] = preload("res://scenes/environment/zone/outskirts.tscn")

func _process(delta: float) -> void:
	if has_node("/root/Main/Player"):
		player_position = get_node("/root/Main/Player").global_position
		_update_chunks()

func _update_chunks() -> void:
	var chunk_x = floor(player_position.x / chunk_size)
	var chunk_z = floor(player_position.z / chunk_size)
	
	# Load chunks in 3x3 grid around player
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			var nx = chunk_x + dx
			var nz = chunk_z + dz
			var key = "%d_%d" % [nx, nz]
			if not chunks.has(key) and chunks.size() < max_chunks:
				_load_chunk(nx, nz)
	
	# Unload distant chunks
	var keys_to_unload = []
	for k in chunks.keys():
		var parts = k.split("_")
		var cx = parts[0].to_int()
		var cz = parts[1].to_int()
		var dist = Vector2(cx - chunk_x, cz - chunk_z).length() * chunk_size
		if dist > unload_distance:
			keys_to_unload.append(k)
	
	for k in keys_to_unload:
		_unload_chunk(k)

func _load_chunk(chunk_x: int, chunk_z: int) -> void:
	var key = "%d_%d" % [chunk_x, chunk_z]
	var origin = Vector3(chunk_x * chunk_size, 0, chunk_z * chunk_size)

	# Leave the Shaheed Minar Road landmark area to its own scene.
	if Rect2(origin.x, origin.z, chunk_size, chunk_size).intersects(LANDMARK_BOX):
		chunks[key] = {
			"origin": origin,
			"zone": "landmark_reserved",
			"instance": null,
			"loaded_at": Time.get_ticks_msec(),
		}
		return
	
	# Determine zone type based on position (simple heuristic)
	var zone = _get_zone_type(chunk_x, chunk_z)
	
	# Instantiate chunk scene if template exists
	var chunk_instance = null
	if _chunk_scenes.has(zone):
		chunk_instance = _chunk_scenes[zone].instantiate()
		add_child(chunk_instance)
		chunk_instance.global_position = origin
	
	chunks[key] = {
		"origin": origin,
		"zone": zone,
		"instance": chunk_instance,
		"loaded_at": Time.get_ticks_msec(),
	}
	print("Loaded chunk: %s (%s) at %s" % [key, zone, origin])

func _unload_chunk(key: String) -> void:
	if chunks.has(key):
		var chunk = chunks[key]
		if chunk.instance:
			chunk.instance.queue_free()
		chunks.erase(key)
		print("Unloaded chunk: %s" % [key])

func _get_zone_type(chunk_x: int, chunk_z: int) -> String:
	# Simple zone assignment based on coordinates
	# In production, this would use OSM zoning data
	var dist_from_center = Vector2(chunk_x, chunk_z).length()
	if dist_from_center < 2:
		return "city_center"  # City Center zone
	elif dist_from_center < 5:
		return "residential"  # Residential area
	elif dist_from_center < 8:
		return "institutional"  # Institutional area
	else:
		return "outskirts"  # City Outskirts

func get_chunk_size() -> float:
	return chunk_size

func get_loaded_chunk_count() -> int:
	return chunks.size()
