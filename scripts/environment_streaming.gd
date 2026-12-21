extends Node

# Chunk-based environment streaming manager
# Phase 1: Simple chunk loading/unloading around player

@export var chunk_size: float = 100.0
@export var load_distance: float = 200.0
@export var unload_distance: float = 300.0

var chunks: Dictionary = {}
var player_position: Vector3 = Vector3.ZERO

func _process(delta: float) -> void:
	# Update player position reference
	if has_node("/root/Main/Player"):
		player_position = get_node("/root/Main/Player").global_position
		_update_chunks()

func _update_chunks() -> void:
	# Calculate which chunks should be loaded
	var chunk_x = floor(player_position.x / chunk_size)
	var chunk_z = floor(player_position.z / chunk_size)
	
	var key = "%d_%d" % [chunk_x, chunk_z]
	
	# Load current chunk if not loaded
	if not chunks.has(key):
		_load_chunk(chunk_x, chunk_z)
	
	# Load neighboring chunks
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			var nx = chunk_x + dx
			var nz = chunk_z + dz
			var nkey = "%d_%d" % [nx, nz]
			if not chunks.has(nkey):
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
	
	# In a full implementation, this would instantiate chunk scenes
	# For Phase 1, we track the chunk as loaded
	chunks[key] = {
		"origin": origin,
		"loaded_at": Time.get_ticks_msec(),
		"entities": []
	}
	print("Loaded chunk: %s at %s" % [key, origin])

func _unload_chunk(key: String) -> void:
	if chunks.has(key):
		chunks.erase(key)
		print("Unloaded chunk: %s" % [key])

func get_chunk_size() -> float:
	return chunk_size
