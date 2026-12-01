# Implementation Summary

## Commits
| Phase | Commit | Description |
|-------|--------|-------------|
| 1     | 29b9f4c | native toolbars for Settings + Add |
| 2     | ea3d441 | move Edit and New Folder into the top toolbar |

Both commits pushed to `origin/alanvardy-var-1186-use-toolbars-for-icons`.

## Automated Checks
- [x] `make build` — iOS/macOS/warnings-as-errors legs compile (Phase 1)
- [x] `make test-unit` — 728 tests in 74 suites pass (Phase 1)
- [x] `make test-ui` — `createChecklistButton` / `settingsButton` still resolve; 4 tests pass (Phase 1)
- [x] `make build` (Phase 2)
- [x] `make test-unit` — 728 tests in 74 suites pass (Phase 2)
- [x] `make test-ui` — 4 tests pass (Phase 2)
- [x] `./scripts/test.sh` — `gate: ok` (72 shell tests pass) (Phase 2)

## Manual Verification Items (from the plan)
- [ ] `make run` — seeded launch on the iPhone 17 simulator shows **Settings** in the top-leading bar, **Add** in the bottom bar, the old floating plates gone, and no 100pt gap above the card.
- [ ] On the real iPhone Duo outer display (`bash scripts/appstore-screenshots.sh --duo-pose folded iphone-duo`, or `run-devices.sh`): Settings + Add sit in the **vertical bar along the trailing edge**, not top/bottom. If they are still horizontal, add the availability-gated `.axisBehavior(.verticalPreferred)` fallback to each `ToolbarItem`.
- [ ] Pushed `ChecklistDetailView` still shows only its own toolbar (no root items leaking).
- [ ] `make run` on the iPhone 17 simulator: top-leading **Settings**; top-trailing **Edit** once the seeded list is non-empty; entering edit mode shows **New Folder** beside it and flips the label to **Done**; **Add** stays in the bottom bar; nothing is drawn inside the scroll content above the card.
- [ ] On the iPhone Duo outer display all four items (Settings, Edit/Done, New Folder when editing, Add) stack in the trailing vertical bar; overflow keeps Settings + Edit visible.
- [ ] Re-run the relevant App Store capture (`bash scripts/appstore-screenshots.sh iphone-duo`) and confirm the outer-portrait shots show the vertical bar (evidence only; no generated PNG is committed).
- [ ] Update the repo-local `AGENTS.md` toolbar/conventions note if it still describes the floating plates.

## Observations
- `CardPlate.iconForeground` is now unused by app code (only its tests reference it). The plan explicitly says the other `CardPlate` members stay, so it was left in place rather than widening scope.
- Duo-outer vertical-bar behaviour is system-driven and device-only; the plan's availability-gated `.axisBehavior(.verticalPreferred)` fallback was deliberately not added unless a device check shows a horizontal bar.
- A pre-existing branch placeholder file `DELETEME` (noted "git rm before merging") was removed in a separate `chore: remove branch placeholder` commit (`8fa027f`) to keep the tree clean for the phase commits.
