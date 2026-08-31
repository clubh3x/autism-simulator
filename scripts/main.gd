extends Control

const GameStateModel := preload("res://scripts/game_state.gd")
const MondayDataModel := preload("res://data/monday_data.gd")
const EncounterScene := preload("res://scenes/encounter_screen.tscn")

const BG := Color("10141d")
const PANEL := Color("171c2a")
const PANEL_ALT := Color("1e2535")
const BORDER := Color("3b4055")
const TEXT := Color("e8e9f1")
const MUTED := Color("aeb2c0")
const PURPLE := Color("bd7af4")
const TEAL := Color("58d6d0")
const YELLOW := Color("ffd34e")
const GREEN := Color("9bd65c")
const CORAL := Color("f17f8c")

var game_state: GameState
var notice_label: Label
var screen_mode: String = "day"
var active_encounter: Dictionary = {}
var encounter_screen: EncounterScreen

func _ready() -> void:
	game_state = GameStateModel.new()
	game_state.changed.connect(_on_game_state_changed)
	build_day_overview()

func build_day_overview() -> void:
	screen_mode = "day"
	notice_label = null
	for child: Node in get_children():
		child.queue_free()
	var background := ColorRect.new()
	background.color = BG
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_bottom", 14)
	add_child(margin)

	var layout := HBoxContainer.new()
	layout.add_theme_constant_override("separation", 16)
	margin.add_child(layout)
	layout.add_child(build_sidebar())
	layout.add_child(build_content())

func build_sidebar() -> VBoxContainer:
	var sidebar := VBoxContainer.new()
	sidebar.custom_minimum_size = Vector2(330, 0)
	sidebar.add_theme_constant_override("separation", 12)
	var title_panel := panel()
	var title_box := VBoxContainer.new()
	title_box.add_theme_constant_override("separation", 4)
	title_panel.add_child(title_box)
	title_box.add_child(label("JUST ANOTHER DAY", 28, TEXT))
	title_box.add_child(label("(Not Really)", 18, PURPLE))
	title_box.add_child(label("DAY 1 — MONDAY     " + game_state.time_label, 15, MUTED))
	sidebar.add_child(title_panel)

	var resources_panel := panel()
	var resources_box := VBoxContainer.new()
	resources_box.add_theme_constant_override("separation", 13)
	resources_panel.add_child(resources_box)
	resources_box.add_child(label("RESOURCES", 18, PURPLE))
	resources_box.add_child(resource_row("⚡  ENERGY", int(game_state.resources["energy"]), YELLOW))
	resources_box.add_child(resource_row("〰  SENSORY LOAD", int(game_state.resources["sensory"]), PURPLE))
	resources_box.add_child(resource_row("♟  SOCIAL BANDWIDTH", int(game_state.resources["social"]), TEAL))
	resources_box.add_child(resource_row("▣  STABILITY / ROUTINE", int(game_state.resources["stability"]), GREEN))
	sidebar.add_child(resources_panel)

	var tools_panel := panel()
	var tools_box := VBoxContainer.new()
	tools_box.add_theme_constant_override("separation", 9)
	tools_panel.add_child(tools_box)
	tools_box.add_child(label("TOOLS", 18, PURPLE))
	tools_box.add_child(tool_row("◉  MASK", "Understand subtext and implied meaning.", "COST 10 ENERGY", PURPLE))
	tools_box.add_child(tool_row("◖  NOISE-CANCEL", "Lower sensory input for a short time.", "COMING SOON", TEAL))
	tools_box.add_child(tool_row("♥  SPECIAL INTEREST", "Focus on something you love.", "COMING SOON", CORAL))
	sidebar.add_child(tools_panel)

	var mood_panel := panel()
	mood_panel.add_child(label("MOOD: Anxious\nToo many unknowns. Try to rest when you can.", 15, PURPLE))
	sidebar.add_child(mood_panel)
	return sidebar

func build_content() -> VBoxContainer:
	var content := VBoxContainer.new()
	content.name = "ContentColumn"
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 14)
	var header := panel()
	header.name = "ObjectiveHeader"
	header.custom_minimum_size = Vector2(0, 76)
	header.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	var header_row := HBoxContainer.new()
	header_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	header.add_child(header_row)
	var objective := label("OBJECTIVE:  Get through the day.\nMake it home. That's the win.", 18, TEXT)
	objective.autowrap_mode = TextServer.AUTOWRAP_OFF
	objective.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_row.add_child(objective)
	var header_status := label("▣  LOG     ⚙  OPTIONS     ◉ MASK", 15, MUTED)
	header_status.autowrap_mode = TextServer.AUTOWRAP_OFF
	header_row.add_child(header_status)
	content.add_child(header)

	var day_panel := panel()
	day_panel.name = "DayPanel"
	day_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var day_box := VBoxContainer.new()
	day_box.add_theme_constant_override("separation", 14)
	day_panel.add_child(day_box)
	day_box.add_child(label("YOUR DAY", 19, PURPLE))
	day_box.add_child(label(game_state.last_message, 14, MUTED))
	day_box.add_child(build_timeline())
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	day_box.add_child(spacer)
	day_box.add_child(build_bottom_cards())
	content.add_child(day_panel)
	return content

func build_timeline() -> HBoxContainer:
	var timeline := HBoxContainer.new()
	timeline.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	timeline.add_theme_constant_override("separation", 10)
	var route: Array[Dictionary] = MondayDataModel.route()
	for index: int in route.size():
		var stop: Dictionary = route[index]
		var card := Button.new()
		card.name = "TimelineStop%d" % index
		card.custom_minimum_size = Vector2(145, 205)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var marker := "○"
		var outline := BORDER
		if index < game_state.route_index:
			marker = "✓"
			outline = GREEN
		elif index == game_state.route_index:
			marker = "◎"
			outline = YELLOW
		var action_text := ""
		if index == game_state.route_index and stop.has("action"):
			action_text = "\n\n▶ " + str(stop["action"])
		elif index == game_state.route_index and stop.has("pending_message"):
			action_text = "\n\n▶ NEXT ENCOUNTER"
		card.text = "%s\n%s\n\n%s\n\n%s%s" % [stop["time"], stop["place"], marker, stop["caption"], action_text]
		card.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		card.disabled = index != game_state.route_index
		card.add_theme_color_override("font_color", TEXT)
		card.add_theme_color_override("font_disabled_color", GREEN if index < game_state.route_index else MUTED)
		card.add_theme_stylebox_override("normal", button_style(PANEL_ALT, outline))
		card.add_theme_stylebox_override("hover", button_style(Color("272d3d"), YELLOW, 10))
		card.add_theme_stylebox_override("pressed", button_style(Color("111624"), YELLOW, 10))
		card.add_theme_stylebox_override("disabled", button_style(PANEL_ALT, outline))
		if index == game_state.route_index:
			card.pressed.connect(_on_timeline_pressed.bind(index))
		timeline.add_child(card)
	return timeline

func build_bottom_cards() -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	var events := panel()
	events.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	events.add_child(label("UPCOMING EVENTS\n\n▣  9:00 AM — Team standup\n▣  11:15 AM — 1:1 with manager\n▣  5:30 PM — Grocery run", 16, PURPLE))
	row.add_child(events)
	var tip := panel()
	tip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tip.add_child(label("TODAY'S TIP\n\nYou don't have to mask all day.\nSave energy for what matters.", 16, TEAL))
	row.add_child(tip)
	var progress := panel()
	progress.custom_minimum_size = Vector2(190, 0)
	var route: Array[Dictionary] = MondayDataModel.route()
	var percent := roundi((float(game_state.route_index) / float(route.size() - 1)) * 100.0)
	var elapsed: String = str(route[game_state.route_index].get("elapsed", ""))
	progress.add_child(label("DAY PROGRESS\n\n%d%%\n\n%s" % [percent, elapsed], 16, PURPLE))
	row.add_child(progress)
	return row

func _on_timeline_pressed(index: int) -> void:
	if index != game_state.route_index:
		return
	var stop: Dictionary = MondayDataModel.route()[index]
	if stop.has("next_index"):
		game_state.advance_route(
			int(stop["next_index"]),
			str(stop["next_time"]),
			stop.get("deltas", {}),
			str(stop["result"])
		)
	elif stop.has("encounter_id"):
		open_encounter(str(stop["encounter_id"]))
	elif bool(stop.get("finish", false)):
		build_end_screen()
	else:
		show_placeholder(str(stop.get("pending_message", "This stop is not implemented yet.")))

func _on_game_state_changed() -> void:
	if screen_mode == "day":
		call_deferred("build_day_overview")

func open_encounter(encounter_id: String) -> void:
	active_encounter = MondayDataModel.encounter(encounter_id)
	if active_encounter.is_empty():
		show_placeholder("Encounter data is missing.")
		return
	screen_mode = "encounter"
	for child: Node in get_children():
		child.queue_free()
	encounter_screen = EncounterScene.instantiate() as EncounterScreen
	encounter_screen.setup(active_encounter, game_state)
	encounter_screen.choice_selected.connect(_on_encounter_choice_selected)
	encounter_screen.continue_requested.connect(_on_encounter_continue_requested)
	add_child(encounter_screen)

func _on_encounter_choice_selected(choice_index: int) -> void:
	var choices: Array = active_encounter.get("choices", [])
	if choice_index < 0 or choice_index >= choices.size():
		return
	var choice: Dictionary = choices[choice_index]
	var applied := game_state.resolve_encounter_choice(str(active_encounter["id"]), choice)
	if applied:
		encounter_screen.show_resolution(choice)

func _on_encounter_continue_requested() -> void:
	var encounter_id := str(active_encounter["id"])
	screen_mode = "day"
	game_state.complete_encounter(
		encounter_id,
		int(active_encounter["next_index"]),
		str(active_encounter["next_time"]),
		str(active_encounter["continue_text"])
	)

func build_end_screen() -> void:
	screen_mode = "end"
	for child: Node in get_children():
		child.queue_free()
	var background := ColorRect.new()
	background.color = BG
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var summary := panel()
	summary.name = "EndScreen"
	summary.custom_minimum_size = Vector2(760, 570)
	center.add_child(summary)
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 18)
	summary.add_child(box)
	var heading := label("YOU MADE IT HOME", 36, GREEN)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(heading)
	var subtitle := label("Monday is complete. Getting through the day was the win.", 20, TEXT)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(subtitle)
	var results := label(
		"FINAL RESOURCES\n\n⚡ Energy: %d%%     〰 Sensory Load: %d%%\n♟ Social Bandwidth: %d%%     ▣ Stability: %d%%\n\nEncounters handled: %d / 3\nTimes you masked: %d" % [
			int(game_state.resources["energy"]),
			int(game_state.resources["sensory"]),
			int(game_state.resources["social"]),
			int(game_state.resources["stability"]),
			game_state.completed_encounters.size(),
			game_state.mask_uses,
		],
		19,
		PURPLE
	)
	results.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(results)
	var reassurance := label("There was no perfect route. You made choices based on what you could afford — and now you can rest.", 17, MUTED)
	reassurance.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	reassurance.custom_minimum_size = Vector2(680, 0)
	box.add_child(reassurance)
	var restart := Button.new()
	restart.name = "RestartButton"
	restart.text = "RESTART MONDAY"
	restart.custom_minimum_size = Vector2(0, 56)
	restart.add_theme_font_size_override("font_size", 18)
	restart.add_theme_color_override("font_color", BG)
	restart.add_theme_stylebox_override("normal", button_style(YELLOW, YELLOW))
	restart.add_theme_stylebox_override("hover", button_style(Color("ffe27f"), YELLOW))
	restart.pressed.connect(_on_restart_pressed)
	box.add_child(restart)

func _on_restart_pressed() -> void:
	screen_mode = "day"
	game_state.reset_day()

func panel() -> PanelContainer:
	var result := PanelContainer.new()
	result.add_theme_stylebox_override("panel", panel_style())
	result.add_theme_constant_override("margin_left", 16)
	result.add_theme_constant_override("margin_right", 16)
	result.add_theme_constant_override("margin_top", 14)
	result.add_theme_constant_override("margin_bottom", 14)
	return result

func resource_row(title: String, value: int, accent: Color) -> VBoxContainer:
	var row := VBoxContainer.new()
	row.add_child(label(title + "     " + str(value) + "%", 15, accent))
	var bar := ProgressBar.new()
	bar.max_value = 100
	bar.value = value
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(0, 14)
	bar.add_theme_stylebox_override("background", button_style(Color("0d111b"), BORDER, 7))
	bar.add_theme_stylebox_override("fill", button_style(accent, accent, 7))
	row.add_child(bar)
	return row

func tool_row(title: String, description: String, cost: String, accent: Color) -> VBoxContainer:
	var row := VBoxContainer.new()
	row.add_child(label(title + "   " + cost, 14, accent))
	row.add_child(label(description, 13, MUTED))
	return row

func label(text_value: String, font_size: int, color: Color) -> Label:
	var result := Label.new()
	result.text = text_value
	result.add_theme_font_size_override("font_size", font_size)
	result.add_theme_color_override("font_color", color)
	result.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return result

func panel_style() -> StyleBoxFlat:
	return button_style(PANEL, BORDER, 14)

func button_style(fill: Color, outline: Color, radius: int = 10) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = outline
	style.set_border_width_all(1)
	style.set_corner_radius_all(radius)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	return style

func show_placeholder(message: String) -> void:
	if notice_label == null or not is_instance_valid(notice_label):
		notice_label = label(message, 16, YELLOW)
		notice_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		notice_label.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
		notice_label.position.y = -58
		add_child(notice_label)
	else:
		notice_label.text = message
