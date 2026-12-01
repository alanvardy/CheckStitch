# Done

- **What was built**: VAR-1187 colour-scheme fix for the main checklist card —
  removed the coloured card border (both the list card and empty-state card
  overlays, plus the now-dead `CardPlate.border(for:)`), changed the dark-mode
  plate fill from solid black to translucent `Color.black.opacity(0.6)` (light
  plate unchanged), and made the run/play glyph scheme-aware
  (`CardPlate.runIconFill(for:)`: white in dark, black in light).
- **Commit SHA(s)**: `3a2d22adf3c7eb5119cb2298182dbf7688b065b8`
  (pushed to `origin/alanvardy-var-1187-improve-colour-scheme`).
- **Verification**: `make test-unit` — 726 tests in 74 suites passed, 0
  failures (re-run by the supervisor against the committed state after the
  worker's run).
- **Reviewer findings**: No blockers. Nits (deferred, non-blocking):
  1. `CardPlateTests.swift:17` `!= Color.black` assertion is redundant next to
     the strong `== Color.black.opacity(0.6)` pin on line 18; it relies on
     `Color` opacity-sensitive equality.
  2. `runIconFill` lives in the `CardPlate` namespace; defensible as the shared
     styling namespace but a mild naming stretch.
- **Remaining manual items**:
  - Visual confirmation on a device/simulator that the translucent dark plate
    keeps rows readable over a wallpaper (opacity 0.6 is a tunable choice; the
    ticket's readability requirement cannot be asserted headlessly).
  - The pre-existing unstaged `DELETEME` removal (branch placeholder) was left
    out of the implementation commit, per the repo's separate "remove branch
    placeholder" convention.
  - Full gate `bash scripts/test.sh` was not run (SMALL process uses the
    targeted `make test-unit` only).
