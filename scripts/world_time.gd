extends Node
class_name WorldTime

# Day/night cycle system
# Phase 1: Time progression, sky lighting, streetlight control

@export var time_of_day: float = 12.0  # 0-24 hours
@export var day_length_minutes: float = 30.0  # Real minutes per in-game day
@export var sky: DirectionalLight3D = null
@export var sky_material: SkyMaterial = null
@export var streetlights: Array = []

var time_multiplier: float = 0.0
var is_night: bool = false

func _ready() -> void:
	# Calculate time multiplier: 24 hours / day_length_minutes
	time_multiplier = 24.0 / (day_length_minutes * 60.0)
	
	# Initialize streetlights
	update_streetlights()

func _process(delta: float) -> void:
	time_of_day += time_multiplier * delta
	if time_of_day >= 24.0:
		time_of_day -= 24.0
	
	update_lighting()

func update_lighting() -> void:
	# Calculate sun angle based on time of day
	# 6:00 = sunrise, 12:00 = noon, 18:00 = sunset, 0:00 = midnight
	var angle = (time_of_day / 24.0) * TAU
	
	# Sun position
	var sun_x = cos(angle)
	var sun_z = sin(angle)
	var sun_y = sin(angle * 0.5)  # Sun arc
	
	if sky:
		sky.direction = Vector3(sun_x, sun_y, sun_z).normalized()
	
	# Sky color gradient
	if sky_material:
		var sky_color = Color(
			0.5 + 0.5 * sun_y,  # More blue during day
			0.6 + 0.4 * sun_y,
			0.8 + 0.2 * sun_y,
			1.0
		)
		sky_material.sky_color = sky_color
	
	# Ambient light
	var ambient = 0.3 + 0.7 * clamp(sun_y, 0, 1)
	rendering_environment_ambient_light_color = Color(ambient, ambient, ambient, 1.0)
	
	# Day/night check
	var was_night = is_night
	is_night = time_of_day < 6.0 or time_of_day > 18.0
	
	if is_night != was_night:
		update_streetlights()

func update_streetlights() -> void:
	for light in streetlights:
		if light is Node3D:
			light.visible = is_night

func get_time_string() -> String:
	var hours = floor(time_of_day)
	var minutes = floor((time_of_day - hours) * 60)
	return "%02d:%02d" % [hours, minutes]

func get_time_of_day() -> float:
	return time_of_day
