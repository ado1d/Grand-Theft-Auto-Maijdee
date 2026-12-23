extends Node
class_name TrafficAI

# Traffic AI (Phase 4)
# Vehicles follow lane-based loop routes along the main road in City Center.

const CAR_SCENE: PackedScene = preload("res://scenes/vehicle/car.tscn")
const MOTORCYCLE_SCENE: PackedScene = preload("res://scenes/vehicle/motorcycle.tscn")

@export var traffic_speed: float = 8.0
@export var waypoint_radius: float = 2.0
@export var stop_distance: float = 14.0

# Two opposing lane loops around the main road (x = +2 north, x = -2 south).
const ROUTES: Array = [
	[Vector3(2, 0, -24), Vector3(2, 0, 24), Vector3(-2, 0, 24), Vector3(-2, 0, -24)],
	[Vector3(-2, 0, 24), Vector3(-2, 0, -24), Vector3(2, 0, -24), Vector3(2, 0, 24)],
]

var vehicle_nodes: Array = []
var routes: Dictionary = {}
var route_indices: Dictionary = {}

func _ready() -> void:
	_spawn_default_vehicles()
	_collect_vehicles()

func _spawn_default_vehicles() -> void:
	var scenes = [CAR_SCENE, MOTORCYCLE_SCENE]
	for i in range(scenes.size()):
		var vehicle = scenes[i].instantiate()
		add_child(vehicle)
		vehicle.name = "TrafficVehicle%d" % i
		vehicle.global_position = ROUTES[i][0] + Vector3(0, 0.2, 0)
		assign_route(vehicle, ROUTES[i])
		vehicle_nodes.append(vehicle)

func _collect_vehicles() -> void:
	for child in get_children():
		if child is VehicleBody3D and not vehicle_nodes.has(child):
			vehicle_nodes.append(child)

func assign_route(vehicle: Node, route: Array) -> void:
	routes[vehicle.name] = route
	route_indices[vehicle.name] = 0

func update_vehicle(vehicle: Node, delta: float) -> void:
	var route: Array = routes.get(vehicle.name, [])
	if route.is_empty():
		return
	var node := vehicle as VehicleBody3D
	if node == null:
		return

	var index: int = route_indices.get(vehicle.name, 0)
	var target: Vector3 = route[index]
	var to_target: Vector3 = target - node.global_position
	to_target.y = 0.0

	# Advance to the next waypoint when close enough.
	if to_target.length() < waypoint_radius:
		index = (index + 1) % route.size()
		route_indices[vehicle.name] = index
		target = route[index]
		to_target = target - node.global_position
		to_target.y = 0.0

	if to_target.length() < 0.01:
		return

	# Obey red lights: stop when approaching a red signal.
	if _should_stop(node):
		node.linear_velocity = Vector3(0.0, node.linear_velocity.y, 0.0)
		return

	var direction := to_target.normalized()
	node.linear_velocity = Vector3(
		direction.x * traffic_speed,
		node.linear_velocity.y,
		direction.z * traffic_speed
	)
	node.rotation.y = lerp_angle(node.rotation.y, atan2(direction.x, direction.z), 3.0 * delta)

func _should_stop(node: VehicleBody3D) -> bool:
	for light in get_tree().get_nodes_in_group("traffic_lights"):
		if light is TrafficLight and light.is_red():
			if node.global_position.distance_to(light.global_position) < stop_distance:
				return true
	return false

func update(delta: float) -> void:
	for vehicle in vehicle_nodes:
		if is_instance_valid(vehicle):
			update_vehicle(vehicle, delta)

func _process(delta: float) -> void:
	update(delta)
