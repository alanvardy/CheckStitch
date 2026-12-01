# Task

Improve the colour scheme of the main checklist card in CheckStitch (VAR-1187).
The interface is currently very blue-dominant on the main screen. Make these
three changes to the main card treatment:

1. **No blue border** — remove the coloured stroke currently drawn around the
   main checklist card. (`CardPlate.border(for:)` returns `Color.blue` in dark
   mode today; the border is applied as a `RoundedRectangle(...).stroke(...)`
   overlay on the main list card and the empty-state card in `ContentView`.)
2. **Translucent instead of black in dark mode** — the card's plate fill
   (`CardPlate.plateFill(for:)`) is solid `Color.black` in dark mode; change it
   to a translucent material/fill so the background photo/wallpaper shows
   through while rows stay readable. Keep the existing off-white light-mode
   plate.
3. **Run icon colour** — the run (play) glyph in each checklist row
   (`createRemindersButton` in `ContentView`) should be white in dark mode and
   black in light mode. It currently inherits the default/accent tint.

Update `CardPlateTests.swift` to pin the new decisions (e.g. the dark plate is
no longer solid black, and the border no longer returns blue), and remove any
assertions for behaviour that no longer exists. Verify with `make test-unit`
before the full gate `bash scripts/test.sh`.

## Why SMALL

Single module (the `CheckStitch` app target), ~3 files, follows the existing
`CardPlate` styling-namespace pattern. The ticket specifies the desired outcome
exactly, so there is no design decision to make; no schema, no new subsystem,
no shared/convention code, and tests are few and local.

## Key files

- `CheckStitch/CardPlate.swift` — `plateFill(for:)` (dark = solid black) and
  `border(for:)` (dark = blue); the styling decisions live here.
- `CheckStitch/ContentView.swift` — the two `RoundedRectangle(...).stroke(...)`
  border overlays (~lines 446-452 list card, ~666-672 empty state) and
  `createRemindersButton` run glyph (~line 705).
- `CheckStitchTests/CardPlateTests.swift` — headless pins for the plate fill,
  icon fill and border colours; must be updated alongside.
- `CheckStitch/ChecklistSelectionView.swift` — uses `iconPlateFill`/border for
  the selection action plates; not part of the main card, only touch if the
  border removal is intended to be shared.
