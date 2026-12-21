extends Node
class_name RandomEncounter

# Random encounters/events (Phase 4)
# Timer-driven random events: lost wallet, robbery, traffic accident, CNG breakdown.

@export var event_interval: float = 30.0
var timer: float = 0.0
var events: Array = ["lost_wallet", "robbery", "traffic_accident", "cng_breakdown"]

func _process(delta: float) -> void:
	timer += delta
	if timer >= event_interval:
		timer = 0.0
		_trigger_random_event()

func _trigger_random_event() -> void:
	var event: String = events[randi() % events.size()]
	if event == "lost_wallet":
		print("Random encounter: lost wallet found near the market")
	elif event == "robbery":
		print("Random encounter: robbery in progress in the residential area")
	elif event == "traffic_accident":
		print("Random encounter: traffic accident on a main road")
	elif event == "cng_breakdown":
		print("Random encounter: CNG auto-rickshaw broke down")
