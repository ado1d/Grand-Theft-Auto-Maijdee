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
var world_time: WorldTime = null

func _ready() -> void:
	# Initialize input handler
	input_handler = InputHandler.new()
	add_child(input_handler)
	input_handler.name = "InputHandler"
	
	# Initialize world time
	world_time = WorldTime.new()
	add_child(world_time)
	world_time.name = "WorldTime"

	# Phase 4: Living City systems
	var npc_scheduler = NpcRoutineScheduler.new()
	add_child(npc_scheduler)
	npc_scheduler.name = "NpcRoutineScheduler"

	var traffic_ai = TrafficAI.new()
	add_child(traffic_ai)
	traffic_ai.name = "TrafficAI"

	var shop_interaction = ShopInteraction.new()
	add_child(shop_interaction)
	shop_interaction.name = "ShopInteraction"

	var police_patrol = PolicePatrol.new()
	add_child(police_patrol)
	police_patrol.name = "PolicePatrol"

	var random_encounter = RandomEncounter.new()
	add_child(random_encounter)
	random_encounter.name = "RandomEncounter"
	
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
	
	print("MAIJDÉE: OPEN WORLD - Phase 1 Prototype initialized")

func _process(delta: float) -> void:
	# Pause menu
	if input_handler.is_action_just_pressed("pause"):
		var paused = get_tree().paused
		get_tree().paused = not paused
		Input.set_mouse_mode(
			Input.MOUSE_MODE_VISIBLE if not paused else Input.MOUSE_MODE_CAPTURED
		)
