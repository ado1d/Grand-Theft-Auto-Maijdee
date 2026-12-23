extends Node3D
class_name TrafficLight

# Simple traffic light: cycles green -> yellow -> red, exposes is_red().
# Vehicles in the traffic_lights group stop while red.

@export var red_time: float = 9.0
@export var green_time: float = 11.0
@export var yellow_time: float = 2.5

var _state: String = "green"
var _timer: float = 0.0

func _ready() -> void:
	add_to_group("traffic_lights")
	# Stagger cycles between intersections/lights.
	_timer = float(abs(str(global_position).hash()) % 8)
	_apply_bulbs()

func _process(delta: float) -> void:
	_timer += delta
	match _state:
		"green":
			if _timer >= green_time:
				_state = "yellow"
				_timer = 0.0
				_apply_bulbs()
		"yellow":
			if _timer >= yellow_time:
				_state = "red"
				_timer = 0.0
				_apply_bulbs()
		"red":
			if _timer >= red_time:
				_state = "green"
				_timer = 0.0
				_apply_bulbs()

func is_red() -> bool:
	return _state == "red"

func _apply_bulbs() -> void:
	_set_bulb("BulbRed", Color(0.9, 0.12, 0.1), _state == "red")
	_set_bulb("BulbYellow", Color(0.95, 0.68, 0.08), _state == "yellow")
	_set_bulb("BulbGreen", Color(0.12, 0.85, 0.3), _state == "green")

func _set_bulb(node_name: String, color: Color, on: bool) -> void:
	var mi := get_node_or_null(node_name) as MeshInstance3D
	if mi == null:
		return
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.4
	mat.emission_enabled = true
	mat.emission = color
	mat.emission_energy_multiplier = 1.2 if on else 0.05
	mi.material_override = mat
