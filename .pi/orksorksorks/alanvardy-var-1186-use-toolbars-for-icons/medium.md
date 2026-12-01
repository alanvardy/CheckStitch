# Task

Replace the main-screen (root `ContentView`) custom chrome with native SwiftUI
toolbars for the icons, following Apple's Human Interface Guidelines for
toolbars (https://developer.apple.com/design/human-interface-guidelines/toolbars).

Requirements:

- **iOS:** two toolbars on the main screen:
  - A **top** toolbar holding **Settings** and **Edit**.
  - A **bottom** toolbar holding **Add** (create checklist).
- **iPhone Duo outer screen (portrait):** move the toolbars to a **vertical**
  toolbar layout instead of the standard horizontal top/bottom placement.
- Keep **macOS** behaviour working (it already uses a `NavigationStack`
  `.toolbar`).

Today the iOS root floats 52×52 "plate" buttons (`createButton` top-leading,
`settingsButton` top-trailing) as `.overlay`s, and the Edit toggle sits in the
scroll content header row — the code comments say this was a deliberate
workaround for iOS 26's translucent navigation-toolbar chips. This ticket
reverses that: the icons should become real toolbar items, on both iOS and the
Duo outer screen. The existing `CardPlate` styling and `checkStitchButton()`
modifier are the visual language; decide during the plan whether they still
apply to toolbar items.

## Why MEDIUM

Breadth triggers **MULTI_MODULE (7)** and **CROSS_CUTTING, known ordering (9)**
— a UI-surface change that fans out across iOS + the Duo platform target
(plus the existing macOS toolbar and the UI-test/screenshot fixtures), but it
follows an existing pattern: `DuoOuterPortrait` / `ChecklistLayout.Context`
already supply the Duo-outer branch, and the macOS `.toolbar` block already
shows the native-toolbar idiom. M1 (approach known: native `.toolbar` + HIG,
0–2 unknowns) and M2 (no schema/migration, no new subsystem/integration, no
shared-store/convention risk) hold. No LARGE design-class trigger matched.

## Key files (from recon)

- `CheckStitch/ContentView.swift` — the sole screen; `body`'s iOS `.overlay`
  blocks (~lines 140–160), macOS `.toolbar` block (~lines 59–85),
  `createButton` / `settingsButton` / `editToggleButton` (~lines 364–456),
  `createButtonPlacement`, `layoutContext`, and the iOS in-content header row
  (~lines 455–500).
- `CheckStitch/DuoOuterPortrait.swift` — platform wrapper; `context(...)` and
  `machineIdentifier`.
- `CheckStitchCore/Sources/CheckStitchCore/DuoDisplay.swift` — pure
  `isOuterPortrait` machine check.
- `CheckStitchCore/Sources/CheckStitchCore/ChecklistLayout.swift` —
  `Context.isDuoOuterPortrait`, insets/width; the hook for a vertical-toolbar
  context decision.
- `CheckStitch/CardPlate.swift`, `CheckStitch/CheckStitchButtonModifier.swift`
  — the plate styling / toolbar-chip-clearing modifier used by the current
  chrome (also used by `ChecklistSelectionView`, `ChecklistDetailView`,
  `SettingsView` — do not break those).
- `CheckStitchUITests/CheckStitchUITests.swift` — asserts
  `createChecklistButton` and `settingsButton` exist; keep the accessibility
  identifiers stable.
- `scripts/appstore-screenshots.sh` + `scripts/fixtures/` — the
  `iphone-duo-outer-portrait` class and `--ui-testing-force-duo-outer` seam
  need to reflect the vertical toolbar.
- Localization: `CheckStitch/Localizable.xcstrings` (if any new user-facing
  label/accessibility string is added) — see the `localization` skill.
- `CheckStitchCore/Sources/CheckStitchCore/LaunchSeams.swift` — `forceDuoOuter`
  seam, if the plan needs a new launch argument.
- Reference for toolbars: the `apple-human-interface-guidelines` skill.
