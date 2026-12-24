extends Node3D
class_name Main

# Main game scene controller
# Phase 1: Initialize systems, manage game state

@export var player_scene: PackedScene = null
@export var camera_scene: PackedScene = null
@export var street_scene: PackedScene = null

var player: PlayerController = null
var camera: ThirdPersonCamera = null
var input_handler: InputHandler = null

func _ready() -> void:
	# InputHandler is defined in the main scene
	input_handler = get_node_or_null("/root/Main/InputHandler") as InputHandler
	if input_handler == null:
		push_error("InputHandler node not found in the main scene")

	# Phase 4: Living City systems
	var traffic_ai = TrafficAI.new()
	add_child(traffic_ai)
	traffic_ai.name = "TrafficAI"

	var random_encounter = RandomEncounter.new()
	add_child(random_encounter)
	random_encounter.name = "RandomEncounter"

	var police_patrol = PolicePatrol.new()
	add_child(police_patrol)
	police_patrol.name = "PolicePatrol"

	var shop_interaction = ShopInteraction.new()
	add_child(shop_interaction)
	shop_interaction.name = "ShopInteraction"

	var npc_scheduler = NpcRoutineScheduler.new()
	add_child(npc_scheduler)
	npc_scheduler.name = "NpcRoutineScheduler"
	# Spawn player
	if player_scene:
		player = player_scene.instantiate()
		add_child(player)
		player.name = "Player"
		player.global_position = Vector3(0, 1, 0)
	
	# Spawn camera
	if camera_scene:
		camera = camera_scene.instantiate()
		add_child(camera)
		camera.name = "Camera3D"
		if player:
			camera.set_target(player)
	
	# Load street environment
	if street_scene:
		var street = street_scene.instantiate()
		add_child(street)
		street.name = "StreetEnvironment"
	
	# Start the player on Shaheed Minar Road, facing the academic building.
	var scene_player := get_node_or_null("Player") as PlayerController
	if scene_player:
		scene_player.global_position = Vector3(120, 1.2, 8)
		scene_player.spawn_point = Vector3(120, 1.2, 8)

	print("MAIJDÉE: OPEN WORLD - Phase 1 Prototype initialized")

func _process(_delta: float) -> void:
	# Pause menu
	if input_handler and input_handler.is_action_just_pressed("pause"):
		var paused = get_tree().paused
		get_tree().paused = not paused
		Input.set_mouse_mode(
			Input.MOUSE_MODE_VISIBLE if not paused else Input.MOUSE_MODE_CAPTURED
		)
