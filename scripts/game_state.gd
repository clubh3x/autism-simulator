class_name GameState
extends RefCounted

signal changed

var route_index: int = 0
var time_label: String = "7:00 AM"
var last_message: String = "Morning routine went well. You are ready to leave home."
var completed_encounters: Array[String] = []
var resolved_encounters: Dictionary = {}
var mask_uses: int = 0
var resources: Dictionary = {
	"energy": 71,
	"sensory": 28,
	"social": 53,
	"stability": 84,
}

func apply_change(deltas: Dictionary) -> void:
	_apply_deltas(deltas)
	changed.emit()

func advance_route(next_index: int, next_time: String, deltas: Dictionary, message: String) -> void:
	_apply_deltas(deltas)
	route_index = next_index
	time_label = next_time
	last_message = message
	changed.emit()

func _apply_deltas(deltas: Dictionary) -> void:
	for key: String in deltas:
		if resources.has(key):
			resources[key] = clampi(int(resources[key]) + int(deltas[key]), 0, 100)

func mark_complete(encounter_id: String, next_index: int, next_time: String) -> void:
	if not completed_encounters.has(encounter_id):
		completed_encounters.append(encounter_id)
	route_index = next_index
	time_label = next_time
	changed.emit()

func resolve_encounter_choice(encounter_id: String, choice: Dictionary) -> bool:
	if resolved_encounters.has(encounter_id):
		return false
	if bool(choice.get("disabled", false)):
		return false
	var mask_cost := int(choice.get("mask_cost", 0))
	if mask_cost > int(resources["energy"]):
		return false
	resolved_encounters[encounter_id] = true
	if mask_cost > 0:
		resources["energy"] = clampi(int(resources["energy"]) - mask_cost, 0, 100)
		mask_uses += 1
	_apply_deltas(choice.get("deltas", {}))
	last_message = str(choice.get("result", "The encounter is resolved."))
	changed.emit()
	return true

func complete_encounter(encounter_id: String, next_index: int, next_time: String, message: String) -> bool:
	if not resolved_encounters.has(encounter_id) or completed_encounters.has(encounter_id):
		return false
	completed_encounters.append(encounter_id)
	route_index = next_index
	time_label = next_time
	last_message = message
	changed.emit()
	return true

func reset_day() -> void:
	route_index = 0
	time_label = "7:00 AM"
	last_message = "Morning routine went well. You are ready to leave home."
	completed_encounters.clear()
	resolved_encounters.clear()
	mask_uses = 0
	resources = {
		"energy": 71,
		"sensory": 28,
		"social": 53,
		"stability": 84,
	}
	changed.emit()
