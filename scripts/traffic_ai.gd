extends Node
class_name TrafficAI

# Traffic AI (Phase 4)
# Vehicle nodes (VehicleController instances) follow simple waypoint routes.

const CAR_SCENE: PackedScene = preload("res://scenes/vehicle/car.tscn")
const MOTORCYCLE_SCENE: PackedScene = preload("res://scenes/vehicle/motorcycle.tscn")

var vehicle_nodes: Array = []
var routes: Dictionary = {}
var route_indices: Dictionary = {}

func _ready() -> void:
	_spawn_default_vehicles()
	_collect_vehicles()

func _spawn_default_vehicles() -> void:
	for scene in [CAR_SCENE, MOTORCYCLE_SCENE]:
		var vehicle = scene.instantiate()
		add_child(vehicle)
		vehicle_nodes.append(vehicle)

func _collect_vehicles() -> void:
	for child in get_children():
		if child is VehicleController:
			if not vehicle_nodes.has(child):
				vehicle_nodes.append(child)

func assign_route(vehicle: Node, route: Array) -> void:
	routes[vehicle.name] = route
	route_indices[vehicle.name] = 0

func update_vehicle(vehicle: Node, delta: float) -> void:
	var route: Array = routes.get(vehicle.name, [])
	if route.is_empty():
		return
	var index: int = route_indices.get(vehicle.name, 0)
	var node: VehicleBody3D = vehicle as VehicleBody3D
	if node == null:
		return
	var target: Vector3 = route[index]
	if node.global_position.distance_to(target) < 1.0:
		index = (index + 1) % route.size()
		route_indices[vehicle.name] = index
		target = route[index]
	var direction: Vector3 = node.global_position.direction_to(target)
	node.linear_velocity = direction * 5.0

func update(delta: float) -> void:
	for vehicle in vehicle_nodes:
		update_vehicle(vehicle, delta)

func _process(delta: float) -> void:
	update(delta)
