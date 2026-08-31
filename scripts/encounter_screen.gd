class_name EncounterScreen
extends Control

signal choice_selected(choice_index: int)
signal continue_requested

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

var encounter_data: Dictionary = {}
var game_state: GameState
var resolved: bool = false
var choice_buttons: Array[Button] = []
var resource_bars: Dictionary = {}
var resource_value_labels: Dictionary = {}
var result_label: Label
var continue_button: Button

func setup(data: Dictionary, state: GameState) -> void:
	encounter_data = data
	game_state = state

func _ready() -> void:
	build_screen()

func build_screen() -> void:
	var background := ColorRect.new()
	background.color = BG
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 14)
	margin.add_theme_constant_override("margin_right", 14)
	margin.add_theme_constant_override("margin_top", 12)
	margin.add_theme_constant_override("margin_bottom", 12)
	add_child(margin)

	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 14)
	margin.add_child(columns)
	columns.add_child(build_left_sidebar())
	columns.add_child(build_center_column())
	columns.add_child(build_right_sidebar())

func build_left_sidebar() -> VBoxContainer:
	var sidebar := VBoxContainer.new()
	sidebar.custom_minimum_size = Vector2(300, 0)
	sidebar.add_theme_constant_override("separation", 12)

	var title_panel := panel()
	var title_box := VBoxContainer.new()
	title_box.add_theme_constant_override("separation", 4)
	title_panel.add_child(title_box)
	title_box.add_child(make_label("JUST ANOTHER DAY", 25, TEXT))
	title_box.add_child(make_label("DAY 1 — MONDAY     " + game_state.time_label, 14, MUTED))
	title_box.add_child(make_label("LOCATION: " + str(encounter_data["location"]), 14, PURPLE))
	sidebar.add_child(title_panel)

	var resources_panel := panel()
	var resources_box := VBoxContainer.new()
	resources_box.add_theme_constant_override("separation", 12)
	resources_panel.add_child(resources_box)
	resources_box.add_child(make_label("RESOURCES", 18, PURPLE))
	resources_box.add_child(resource_row("energy", "⚡  ENERGY", YELLOW))
	resources_box.add_child(resource_row("sensory", "〰  SENSORY LOAD", PURPLE))
	resources_box.add_child(resource_row("social", "♟  SOCIAL BANDWIDTH", TEAL))
	resources_box.add_child(resource_row("stability", "▣  STABILITY / ROUTINE", GREEN))
	sidebar.add_child(resources_panel)

	var status_panel := panel()
	var status_box := VBoxContainer.new()
	status_panel.add_child(status_box)
	status_box.add_child(make_label("STATUS", 18, PURPLE))
	status_box.add_child(make_label(masking_status() + "\n◖ Noise-cancelling: In backpack\n★ Special interest: Space / sci-fi", 14, MUTED))
	sidebar.add_child(status_panel)

	var objective_panel := panel()
	objective_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	objective_panel.add_child(make_label("OBJECTIVE\n\nMake it through the workday and get home.", 15, TEXT))
	sidebar.add_child(objective_panel)
	return sidebar

func build_center_column() -> VBoxContainer:
	var center := VBoxContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.add_theme_constant_override("separation", 12)

	var scene_panel := panel()
	scene_panel.custom_minimum_size = Vector2(0, 240)
	scene_panel.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	var scene_box := VBoxContainer.new()
	scene_box.alignment = BoxContainer.ALIGNMENT_CENTER
	scene_panel.add_child(scene_box)
	var location := make_label(str(encounter_data["location"]), 16, MUTED)
	location.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	scene_box.add_child(location)
	var portrait := make_label("◉\n\n" + str(encounter_data["character"]) + "\nIllustrated character placeholder", 24, PURPLE)
	portrait.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	scene_box.add_child(portrait)
	center.add_child(scene_panel)

	var dialogue_panel := panel()
	dialogue_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var dialogue_box := VBoxContainer.new()
	dialogue_box.add_theme_constant_override("separation", 10)
	dialogue_panel.add_child(dialogue_box)
	dialogue_box.add_child(make_label(str(encounter_data["intro"]), 16, MUTED))
	dialogue_box.add_child(make_label(str(encounter_data["character"]) + ":", 20, PURPLE))
	dialogue_box.add_child(make_label("“" + str(encounter_data["dialogue"]) + "”", 22, TEXT))
	dialogue_box.add_child(make_label(str(encounter_data["uncertainty"]), 16, MUTED))

	var choices: Array = encounter_data.get("choices", [])
	for index: int in choices.size():
		var choice: Dictionary = choices[index]
		var mask_cost := int(choice.get("mask_cost", 0))
		var unavailable := bool(choice.get("disabled", false)) or mask_cost > int(game_state.resources["energy"])
		var button := Button.new()
		button.name = "Choice%d" % index
		button.custom_minimum_size = Vector2(0, 54)
		var tag := str(choice["tag"])
		if mask_cost > 0:
			tag = "MASK -%d ENERGY" % mask_cost
			if unavailable:
				tag += " — NOT ENOUGH ENERGY"
		button.text = "›  %s     [%s]" % [str(choice["text"]), tag]
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		button.disabled = unavailable
		button.add_theme_font_size_override("font_size", 16)
		button.add_theme_color_override("font_color", TEXT)
		button.add_theme_color_override("font_disabled_color", MUTED)
		button.add_theme_stylebox_override("normal", button_style(PANEL_ALT, BORDER))
		button.add_theme_stylebox_override("hover", button_style(Color("272d3d"), YELLOW))
		button.add_theme_stylebox_override("pressed", button_style(Color("111624"), YELLOW))
		button.add_theme_stylebox_override("disabled", button_style(Color("131824"), BORDER))
		button.pressed.connect(_on_choice_pressed.bind(index))
		dialogue_box.add_child(button)
		choice_buttons.append(button)

	result_label = make_label("", 15, YELLOW)
	result_label.name = "ResultLabel"
	result_label.visible = false
	dialogue_box.add_child(result_label)
	continue_button = Button.new()
	continue_button.name = "ContinueButton"
	continue_button.text = str(encounter_data.get("continue_label", "CONTINUE  ›"))
	continue_button.custom_minimum_size = Vector2(0, 50)
	continue_button.visible = false
	continue_button.add_theme_color_override("font_color", BG)
	continue_button.add_theme_stylebox_override("normal", button_style(YELLOW, YELLOW))
	continue_button.add_theme_stylebox_override("hover", button_style(Color("ffe27f"), YELLOW))
	continue_button.pressed.connect(_on_continue_pressed)
	dialogue_box.add_child(continue_button)
	center.add_child(dialogue_panel)
	return center

func build_right_sidebar() -> VBoxContainer:
	var sidebar := VBoxContainer.new()
	sidebar.custom_minimum_size = Vector2(320, 0)
	sidebar.add_theme_constant_override("separation", 12)

	var interpretation_panel := panel()
	interpretation_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var interpretation_box := VBoxContainer.new()
	interpretation_panel.add_child(interpretation_box)
	interpretation_box.add_child(make_label("◉  INTERPRETATION", 19, PURPLE))
	interpretation_box.add_child(make_label("Possible meanings:\n\n" + bullet_list(encounter_data.get("meanings", [])), 15, TEXT))
	sidebar.add_child(interpretation_panel)

	var cue_panel := panel(YELLOW)
	cue_panel.add_child(make_label("⚠  SOCIAL CUE DETECTED\n\n" + str(encounter_data["cue"]), 15, YELLOW))
	sidebar.add_child(cue_panel)

	var tips_panel := panel()
	tips_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tips_panel.add_child(make_label("ⓘ  TIPS\n\n" + bullet_list(encounter_data.get("tips", [])), 15, PURPLE))
	sidebar.add_child(tips_panel)
	return sidebar

func resource_row(key: String, title: String, accent: Color) -> VBoxContainer:
	var row := VBoxContainer.new()
	var value := int(game_state.resources[key])
	var value_label := make_label(title + "     " + str(value) + "%", 14, accent)
	resource_value_labels[key] = value_label
	row.add_child(value_label)
	var bar := ProgressBar.new()
	bar.max_value = 100
	bar.value = value
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(0, 13)
	bar.add_theme_stylebox_override("background", button_style(Color("0d111b"), BORDER, 7))
	bar.add_theme_stylebox_override("fill", button_style(accent, accent, 7))
	resource_bars[key] = bar
	row.add_child(bar)
	return row

func refresh_resources() -> void:
	for key: String in resource_bars:
		var value := int(game_state.resources[key])
		var bar := resource_bars[key] as ProgressBar
		bar.value = value
		var value_label := resource_value_labels[key] as Label
		var prefix := value_label.text.get_slice("     ", 0)
		value_label.text = prefix + "     " + str(value) + "%"

func show_resolution(choice: Dictionary) -> void:
	if resolved:
		return
	resolved = true
	for button: Button in choice_buttons:
		button.disabled = true
	result_label.text = "CONSEQUENCE\n" + str(choice["result"])
	result_label.visible = true
	continue_button.visible = true
	refresh_resources()

func _on_choice_pressed(choice_index: int) -> void:
	if resolved:
		return
	choice_selected.emit(choice_index)

func masking_status() -> String:
	var mask_cost := 0
	for choice: Dictionary in encounter_data.get("choices", []):
		mask_cost = int(choice.get("mask_cost", 0))
		if mask_cost > 0:
			break
	if mask_cost == 0:
		return "◉ Masking: Not needed here"
	if int(game_state.resources["energy"]) < mask_cost:
		return "◉ Masking: Unavailable (needs %d energy)" % mask_cost
	return "◉ Masking: Available (costs %d energy)" % mask_cost

func _on_continue_pressed() -> void:
	if not resolved:
		return
	continue_button.disabled = true
	continue_requested.emit()

func bullet_list(items: Array) -> String:
	var lines: Array[String] = []
	for item: Variant in items:
		lines.append("• " + str(item))
	return "\n\n".join(lines)

func panel(outline: Color = BORDER) -> PanelContainer:
	var result := PanelContainer.new()
	result.add_theme_stylebox_override("panel", button_style(PANEL, outline, 14))
	return result

func make_label(text_value: String, font_size: int, color: Color) -> Label:
	var result := Label.new()
	result.text = text_value
	result.add_theme_font_size_override("font_size", font_size)
	result.add_theme_color_override("font_color", color)
	result.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return result

func button_style(fill: Color, outline: Color, radius: int = 10) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = outline
	style.set_border_width_all(1)
	style.set_corner_radius_all(radius)
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 11
	style.content_margin_bottom = 11
	return style
