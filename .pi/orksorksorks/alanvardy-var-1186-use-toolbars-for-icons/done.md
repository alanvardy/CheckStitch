# Done

- **Branch / head SHA**: `alanvardy-var-1186-use-toolbars-for-icons` @ `f250633`
- **Mechanical checks**: `bash scripts/test.sh` → `gate: ok` (72 shell tests,
  728 unit tests, 4 UI tests, all build legs, shellcheck). After the review
  fixes, `make test-unit` → 726 tests in 74 suites passed, `make build`
  (iOS) → BUILD SUCCEEDED, `scripts/l10n-check.sh` → ok (4 catalogs, 194 keys,
  6 languages). No rebase conflicts; no warnings-as-errors regressions.
- **Review outcome**: One bounded reviewer plus own scan. **No blockers.**
  Only one source file's toolbar/plate surface changed against `main`
  (`ContentView.swift`, `CardPlate.swift`, `CardPlateTests.swift`); accessibility
  identifiers and localization keys preserved.
  Applied under `[2]` (fixes worth doing + optional improvements 1–3) in
  commit `f250633`:
  1. Updated stale `CardPlate` doc comments that still described the removed
     floating chrome.
  2. Dropped the dead iOS branch of `createButtonPlacement` (inlined
     `.navigation` into the macOS toolbar).
  3. Removed app-dead `CardPlate.iconForeground` and its two unit tests.
  Declined/deferred: reviewer item 4 (`.bottomBar` vs `safeAreaInset(edge:
  .bottom)` SyncStatusView overlap — runtime-only, no code change until
  observed) and item 5 (toolbar comment wording — still useful context).
  Out of scope: pre-existing duplicate `import CheckStitchCore`.
- **Remaining manual items** (from `plan.md` / `implement.md`, device-only):
  - `make run` — seeded iPhone 17 simulator: Settings top-leading, Edit
    top-trailing once non-empty, New Folder beside it in edit mode (label
    flips to Done), Add in the bottom bar, no 100pt top gap, no floating
    plates.
  - iPhone Duo outer display — confirm all items stack in the trailing
    **vertical** bar; if horizontal, add the availability-gated
    `.axisBehavior(.verticalPreferred)` fallback.
  - Confirm pushed `ChecklistDetailView` shows only its own toolbar (root
    items do not leak).
  - Confirm the new `.bottomBar` create item and the `SyncStatusView`
    safe-area inset coexist without overlap.
  - Re-run the relevant App Store capture to re-baseline the Duo outer shots
    (evidence only; no PNG committed).
