extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var packed := load("res://scenes/main.tscn") as PackedScene
	var main := packed.instantiate()
	root.add_child(main)
	await process_frame
	var header := main.find_child("ObjectiveHeader", true, false) as Control
	_assert(header != null and is_equal_approx(header.size.y, 76.0), "Objective header remains 76px tall")

	var home_button := main.find_child("TimelineStop0", true, false) as Button
	_assert(home_button != null, "Home timeline button exists")
	home_button.pressed.emit()
	await process_frame
	await process_frame
	_assert(main.game_state.route_index == 1, "Home advances to Commute")
	_assert(main.game_state.time_label == "8:05 AM", "Clock advances to 8:05 AM")
	_assert(int(main.game_state.resources["stability"]) == 89, "Morning routine adds 5 Stability")
	var completed_home := main.find_child("TimelineStop0", true, false) as Button
	_assert(completed_home.disabled, "Completed Home stop is locked")

	var commute_button := main.find_child("TimelineStop1", true, false) as Button
	_assert(commute_button != null, "Commute timeline button exists")
	commute_button.pressed.emit()
	await process_frame
	await process_frame
	_assert(main.game_state.route_index == 2, "Commute advances to Office")
	_assert(main.game_state.time_label == "8:30 AM", "Clock advances to 8:30 AM")
	_assert(int(main.game_state.resources["energy"]) == 69, "Commute costs 2 Energy")
	_assert(int(main.game_state.resources["sensory"]) == 34, "Commute adds 6 Sensory Load")
	var office_button := main.find_child("TimelineStop2", true, false) as Button
	_assert(office_button != null and not office_button.disabled, "Office is the active next stop")

	print("[TIMELINE TEST] PASS — Home -> Commute -> Office with expected state changes")
	quit(0)

func _assert(condition: bool, message: String) -> void:
	if condition:
		return
	push_error("[TIMELINE TEST] FAIL — " + message)
	quit(1)
