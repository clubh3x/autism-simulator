# Just Another Day (Not Really): Monday Vertical Slice

## Goal

Create a desktop, UI-first playable prototype of one ordinary Monday. The player manages the social and sensory cost of routine situations while trying to get home. Autism is not framed as an antagonist or a universal statement; the game reflects the creator's experience through mechanics and situations.

## Scope

The slice covers one guided, replayable route:

`Home -> Commute -> Office -> Break-room conversation -> Lunch disruption -> Grocery store -> Home`

The three implemented encounters are the break-room conversation, an unexpected lunch change, and the bright-light grocery run. Home, commute, office arrival, and the final return home are timeline states rather than separate dialogue encounters.

The player uses two screens:

1. **Day overview.** The default screen shows the Monday timeline, objective, resources, tools, active location, future events, and day progress.
2. **Encounter.** An event screen shows a location/character illustration, dialogue, choices, resource/status information, and contextual interpretation cards.

The objective is always: make it through the day and get home. There is no permanent fail state, relationship progression, or branching campaign in this slice.

## Visual Direction

Match the supplied mockups closely: a dark, polished 2D narrative interface with rounded outlined panels, restrained glow, and purple, teal, yellow, blue, and coral status accents. Use a clear monospaced face for dialogue and system information plus a handwritten-style accent face for supporting text.

The day overview follows the second mockup: left resource/tool rail, objective header, illustrated timeline cards, event row, tip card, and progress panel. The encounter follows the first mockup: left status rail, large illustrated scene and creature-character portrait, center dialogue and response stack, and right interpretation/social-cue/tips rail.

Use illustrated placeholder creature portraits and environment art where final art is unavailable. The screen layouts themselves are part of the first deliverable and should not be reduced to a generic debug UI.

## Core Mechanics

Only these mechanics are implemented in this slice:

1. **Resource tradeoffs.** Energy, sensory load, social bandwidth, and routine/stability are displayed and change from scripted decisions.
2. **Masking.** Mask-labelled choices spend energy and present a socially smoother response. Masking is not a universal correct answer.
3. **Day progression.** A scripted Monday route advances time and moves the player through locations after completed encounters.

Implemented choices immediately update visible state, display their narrative result, and move the player to the correct next part of the timeline.

## Placeholder Boundaries

The following appear in the UI but are visibly inactive or explicitly labelled as not implemented: noise-cancelling headphones, special-interest recovery, notes, log, options, mood logic, relationship tracking, dynamic social interpretation, adaptive sensory text distortion, random encounters, and persistent consequences.

Inactive controls must not consume resources, alter state, or strand the player. A concise disabled-state message explains that the feature is coming later.

## Architecture

- `Main` owns navigation and changes between the day overview and encounter screens.
- `DayOverview` renders timeline locations, current progress, resources, tools, objective, and upcoming-event placeholders.
- `EncounterScreen` renders the event scene, character placeholder, dialogue, interpretation cards, and response buttons.
- `GameState` holds the Monday time, active route stop, current resource values, and the completed-event set.
- `MondayData` defines the route and each scripted encounter: prompt, optional interpretation copy, choices, state changes, result copy, and next destination.
- Reusable UI components provide panels, resource bars, timeline stops, tool rows, and dialogue choices.

The screen components read state but do not contain route rules. `GameState` applies a selected choice from `MondayData`, then notifies `Main` to update the active screen.

## Interaction Rules

- The app launches on the day overview at Home.
- Implemented timeline controls lead only to the next available scripted encounter.
- An encounter choice has an obvious selected state and produces a result before navigation resumes.
- The timeline immediately reflects the new time, location, and resource values after state changes.
- All visual resource values remain bounded between 0 and 100.
- The slice remains completable no matter which implemented response is selected.

## Verification

The completed prototype must be manually checked at 16:9 and 16:10 desktop aspect ratios:

1. It launches into the day overview without errors.
2. Each implemented stop and response can be reached and selected.
3. Selecting a response changes the expected dialogue result, time, and displayed resources.
4. Navigation always returns to the correct next overview or encounter state.
5. Every placeholder control is safely inactive and describes its unavailable status.
6. Both screens remain readable without clipped text or unreachable controls.

## Explicitly Out of Scope

This is not a character-navigation game, a full campaign, a simulation of every autistic person's experience, or a complete resource-management system. Tuesday, random event pools, final character art, audio, save data, and advanced coping tools are deferred until Monday is fun and clear.
