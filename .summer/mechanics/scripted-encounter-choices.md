# Mechanic: Scripted Encounter Choices

**Input:** Select the active Office timeline stop, then click one enabled dialogue response. Continue after reading the consequence.

**Response:** The selected response resolves once, applies authored resource deltas, disables every response, displays the consequence, and reveals the continue action.

**Feedback:**

- Visual: selected encounter replaces the day overview; choice buttons visibly disable after resolution; resource bars and consequence text update immediately.
- Audio: no audio is included in this vertical-slice pass; a future response cue can attach to the existing resolution boundary.
- Mechanical: different responses trade Social Bandwidth, Stability, and sometimes Energy. No enabled response is cost-free.

**Failure modes:**

- Repeated click after resolution: ignored by the screen and rejected by `GameState`.
- Disabled Mask choice: cannot emit a choice or change state.
- Continue before resolving: ignored.
- Missing or invalid choice index: ignored without changing state.
- Missing encounter data: day screen displays a concise error notice and remains usable.

**Depth:** The player chooses which kind of cost is affordable now: direct clarification, honest uncertainty, or cautious phrasing. The same encounter can therefore leave later resources in different states.

**Tunables:** Choice resource deltas, result copy, sidebar interpretation copy, next time, and next route index are authored in `data/monday_data.gd`.

**Node graph:**

```text
Main (Control)
├── Day Overview (runtime UI)
└── EncounterScreen (instanced PackedScene)
    └── MarginContainer
        └── HBoxContainer
            ├── Resource / status sidebar
            ├── Scene + dialogue + choices
            └── Interpretation / cue / tips sidebar
```

**Deferred:** Functional masking and audio feedback are part of later passes.
