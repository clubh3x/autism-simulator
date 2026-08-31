extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var packed := load("res://scenes/main.tscn") as PackedScene
	var main := packed.instantiate()
	root.add_child(main)
	await process_frame

	_press(main, "TimelineStop0")
	await process_frame
	await process_frame
	_press(main, "TimelineStop1")
	await process_frame
	await process_frame
	_press(main, "TimelineStop2")
	await process_frame
	await process_frame

	var encounter := main.find_child("EncounterScreen", true, false) as EncounterScreen
	_assert(encounter != null, "Office opens the reusable encounter screen")
	var mask_choice := encounter.find_child("Choice0", true, false) as Button
	_assert(mask_choice != null and not mask_choice.disabled, "Affordable Mask response is enabled")
	mask_choice.pressed.emit()
	await process_frame
	_assert(int(main.game_state.resources["energy"]) == 61, "Office Mask costs 8 Energy")
	_assert(int(main.game_state.resources["social"]) == 55, "Office Mask adds 2 Social")
	_assert(main.game_state.mask_uses == 1, "Office Mask is counted")
	var result_label := encounter.find_child("ResultLabel", true, false) as Label
	_assert(result_label.visible and result_label.text.contains("CONSEQUENCE"), "Consequence is displayed")

	mask_choice.pressed.emit()
	await process_frame
	_assert(int(main.game_state.resources["energy"]) == 61, "Repeated Mask cannot charge twice")

	var continue_button := encounter.find_child("ContinueButton", true, false) as Button
	_assert(continue_button.visible and not continue_button.disabled, "Continue appears after resolution")
	continue_button.pressed.emit()
	await process_frame
	await process_frame
	_assert(main.game_state.route_index == 3, "Encounter continues to Lunch")
	_assert(main.game_state.time_label == "12:00 PM", "Clock advances to noon")
	_assert(main.game_state.completed_encounters.has("break_room"), "Break-room encounter is marked complete")
	var lunch_button := main.find_child("TimelineStop3", true, false) as Button
	_assert(lunch_button != null and not lunch_button.disabled, "Lunch becomes the active timeline stop")

	for stop_name: String in ["TimelineStop3", "TimelineStop4"]:
		_press(main, stop_name)
		await process_frame
		await process_frame
		encounter = main.find_child("EncounterScreen", true, false) as EncounterScreen
		mask_choice = encounter.find_child("Choice0", true, false) as Button
		_assert(not mask_choice.disabled, stop_name + " Mask is affordable")
		mask_choice.pressed.emit()
		await process_frame
		continue_button = encounter.find_child("ContinueButton", true, false) as Button
		continue_button.pressed.emit()
		await process_frame
		await process_frame

	_assert(main.game_state.route_index == 5, "All encounters lead Home")
	_assert(int(main.game_state.resources["energy"]) == 45, "All Mask costs total 24 Energy")
	_assert(main.game_state.mask_uses == 3, "All three Mask uses are counted")
	_assert(main.game_state.completed_encounters.size() == 3, "All encounters are complete")
	_press(main, "TimelineStop5")
	await process_frame
	await process_frame
	_assert(main.find_child("EndScreen", true, false) != null, "Home opens the end summary")
	var restart := main.find_child("RestartButton", true, false) as Button
	_assert(restart != null, "End summary offers restart")
	restart.pressed.emit()
	await process_frame
	await process_frame
	_assert(main.game_state.route_index == 0, "Restart returns to the first stop")
	_assert(int(main.game_state.resources["energy"]) == 71, "Restart restores Energy")
	_assert(main.game_state.mask_uses == 0, "Restart clears Mask uses")

	print("[ENCOUNTER TEST] PASS — Masking, complete Monday, and restart work")
	quit(0)

func _press(main: Node, node_name: String) -> void:
	var button := main.find_child(node_name, true, false) as Button
	_assert(button != null and not button.disabled, node_name + " is available")
	button.pressed.emit()

func _assert(condition: bool, message: String) -> void:
	if condition:
		return
	push_error("[ENCOUNTER TEST] FAIL — " + message)
	quit(1)
