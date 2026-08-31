# Monday Vertical Slice: Implementation Plan

## Baseline

Godot 4.6 project, GL Compatibility renderer, no existing game scenes or scripts. Implementation is desktop-first and uses Godot Control nodes; no network, persistence, or external services are needed.

## 1. Establish the application shell

**Files:** `project.godot`, `scenes/main.tscn`, `scripts/main.gd`

- Set `main.tscn` as the run scene and create the application-level dark background plus responsive root layout.
- Add `Main` navigation that owns `DayOverview` and `EncounterScreen` and exposes only three transitions: launch/review day, open next encounter, and return to the day after a resolved encounter.
- Configure a desktop baseline resolution and scalable Control anchors so 16:9 and 16:10 windows preserve the panel layout.

**Check:** Run the project. It opens directly to a filled day-overview shell with no parser or scene errors.

## 2. Add the Monday state model and scripted data

**Files:** `scripts/game_state.gd`, `data/monday_data.gd`

- Create a `GameState` node/class containing `time_label`, `route_index`, `resources`, and completed encounters.
- Clamp Energy, Sensory Load, Social Bandwidth, and Routine/Stability to 0–100 whenever changes are applied.
- Define a fixed route: Home, Commute, Office, Lunch, Grocery Store, Home.
- Define exactly three encounters: the break-room ambiguous invitation, the lunch-plan disruption, and the bright-light grocery run. Each has prompt text, interpretation/tip copy, choices, result text, state deltas, and next route index.
- Make masking a property of selected choices, not a separate universal action. Its displayed energy cost and state change come from the data.

**Check:** A small debug-only state readout or GDScript assertions confirms each choice changes only intended values and no resource leaves the permitted range.

## 3. Build the reusable visual language

**Files:** `ui/panel_frame.tscn`, `ui/resource_row.tscn`, `ui/tool_row.tscn`, `ui/timeline_stop.tscn`, `ui/dialogue_choice.tscn`, `themes/monday_theme.tres`

- Create reusable rounded, outlined dark panels with subtle inner shading and restrained glow.
- Create resource rows with an icon slot, labelled progress bar, percentage, and colored accent: yellow Energy, purple Sensory, teal Social, and green/blue Stability.
- Create tool rows, timeline cards, and selectable dialogue options with visible selected, hover, disabled, and inactive-placeholder states.
- Use a monospaced font for dialogue/system values and a readable fallback for supporting text. Only introduce a handwritten-style accent font if it is available locally and renders reliably; never require an unlicensed downloaded font.

**Check:** Place every component in a preview scene and inspect that labels do not clip at 16:9 or 16:10.

## 4. Implement the day-overview screen

**Files:** `scenes/day_overview.tscn`, `scripts/day_overview.gd`, `assets/placeholders/`

- Recreate the second reference’s hierarchy: resource/tool rail, objective header, route timeline, current-location marker, upcoming events, tip card, and day-progress card.
- Use local simple placeholder illustration assets or shaped panels for the player and locations: Home, Commute, Office, Lunch, Grocery, and Home return. They must communicate the location without claiming to be final art.
- Render the timeline from `MondayData` and visually distinguish completed, current, next available, and locked stops.
- Make only the next implemented encounter operable. Other route cards are read-only context, not fake buttons.
- Include inactive Log, Options, headphones, special-interest, notes, and mood controls with a short “not implemented in this slice” message.

**Check:** Launching and resolving each event returns to this screen with the right time, active stop, day progress, and resource values.

## 5. Implement the encounter screen

**Files:** `scenes/encounter_screen.tscn`, `scripts/encounter_screen.gd`

- Recreate the first reference’s hierarchy: left status rail; large scene/character illustration area; central dialogue and choice stack; right interpretation, social-cue, and tips cards.
- Populate the screen from the selected encounter data rather than hard-coding individual controls.
- On choice selection, show the chosen state and short result text, apply state deltas once, then offer a clear return/continue action.
- Mask-labelled choices show their energy cost in the option itself. Choices without masking remain available even if their social consequence is less predictable.
- Keep “interpretation” as authored informational copy for the three events; dynamic interpretation remains visibly unavailable.

**Check:** Every choice is selectable once, produces its matching result, and cannot apply duplicate resource changes if clicked again.

## 6. Complete the guided Monday and accessibility pass

**Files:** `scripts/main.gd`, `scripts/game_state.gd`, `scenes/day_overview.tscn`, `scenes/encounter_screen.tscn`

- Ensure all three encounter paths reach the final Home state and a calm end-of-day summary.
- Make keyboard focus and Enter/Space activation work for the next timeline event and dialogue choices.
- Preserve readable contrast, non-color-only state indicators, comfortable text spacing, and no timed dialogue choices.
- Replace any unimplemented interactive control with a disabled/informative state rather than an empty callback.

**Check:** Play the full Monday through each available choice branch, at both target aspect ratios, and confirm there are no dead ends, clipped UI, or console errors.

## 7. Final verification and hygiene

**Files:** `.gitignore` if repository setup is requested later

- Run the project from a clean editor restart.
- Record the tested Godot version and manual flow results in the implementation handoff.
- If the user initializes Git, add `.superpowers/` to `.gitignore` so visual-brainstorm session files are not versioned; retain the design and plan documents under `docs/`.

## Deferred Work

No random event system, saves, relationship model, final art/audio, sensory text distortion, true tools, or subsequent days are included in this implementation plan.
