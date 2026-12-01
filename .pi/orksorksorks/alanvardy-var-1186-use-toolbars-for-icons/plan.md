# Implementation Plan

## Overview

Replace the root `ContentView`'s custom iOS chrome (two floating 52×52
`CardPlate` overlays plus an in-content Edit header row) with native SwiftUI
toolbar items: **Settings + Edit + New Folder** in the top bar and **Add**
(bottom bar). macOS keeps its existing `NavigationStack` `.toolbar` block and
shares the same plain-`Label` button views. The iPhone Duo outer display gets
the vertical bar **for free** from the system once the items live in a native
`.toolbar` inside `NavigationStack` (built with the iOS 27.1+ SDK), so every
item is given an SF Symbol so it can ride the vertical bar.

**Recon-established decisions**

- **Native toolbar, no plates.** The ticket reverses the plate workaround, so
  `createButton`/`settingsButton` drop their `#if os(iOS)` plate branches and
  `.checkStitchButton()`; they become one cross-platform `Label`. Native
  Liquid-Glass chrome owns the shape (same reasoning already documented in
  `SettingsView.swift:123–132` / `ChecklistDetailView.swift:152–159`).
- **Symbols on every item.** With `axisBehavior == .automatic`, symbol-based
  items support both axes, but text-only items stay horizontal and, on the Duo
  outer display where no horizontal bar exists, are not shown
  ([Apple: ToolbarItemAxisBehavior.automatic](https://developer.apple.com/documentation/swiftui/toolbaritemaxisbehavior/automatic)).
  So `editToggleButton` and the new `New Folder` become `Label`s too, not text
  buttons — otherwise Edit/New Folder would vanish on the Duo outer screen.
- **No explicit `axisBehavior` / `toolbarVerticalBehavior`.** Automatic
  inference already puts symbol items in the vertical bar; adding the 27.1-only
  APIs would force `if #available` branches for no gain. If the device check in
  Phase 1 shows a horizontal bar, the fallback is a `.axisBehavior(.verticalPreferred)`
  availability wrapper on the `ToolbarItem`s — noted here so it is not an open
  question.
- **No new localization.** `Edit`, `Done`, `New Folder`, `Settings`,
  `Create checklist` already exist in `CheckStitch/Localizable.xcstrings`, so
  no `LocalizationFixtures.requiredKeys` entry is added.
- **CardPlate stays for its other callers.** `ChecklistSelectionView` and
  `ChecklistDetailView` still use `iconPlateFill`/`iconForeground`/
  `checkStitchButton`; only the now-obsolete `checklistTopMargin` leaves.

---

## Phase 1: Walking skeleton — native toolbars for Settings + Add

The thinnest end-to-end path: kill the two floating overlays, put Settings in
the top bar and Add in the bottom bar as native toolbar items, and drop the
100pt top clearance. Edit stays in the in-content header for this phase.

### Changes

#### 1. iOS toolbars replace the overlays
**File**: `CheckStitch/ContentView.swift`
**Action**: modify

Delete the `#if os(iOS)` `.overlay(alignment: .topLeading)` /
`.overlay(alignment: .topTrailing)` block (`ContentView.swift:139–162`) and
its stale comment. Insert an iOS `.toolbar` on the same `Group` that carries
the macOS toolbar, right after the macOS `#endif` (`ContentView.swift:85`):

```swift
#if os(iOS)
    // Native bar items, not floating plates. Because the items live in a
    // real .toolbar inside the NavigationStack and the binary is built with
    // the iOS 27.1+ SDK, the system moves them into the vertical bar on the
    // iPhone Duo outer display automatically. Each item is a Label with an
    // SF Symbol so it can ride the vertical axis; text-only items stay
    // horizontal (and disappear when no horizontal bar exists).
    .toolbar {
        if path.isEmpty {
            ToolbarItem(placement: .topBarLeading) {
                settingsButton
            }
            ToolbarItem(placement: .bottomBar) {
                createButton
            }
        }
    }
#endif
```

#### 2. Cross-platform plain-label buttons
**File**: `CheckStitch/ContentView.swift`
**Action**: modify

Collapse the `#if os(iOS)` / `#else` split in `createButton`
(`ContentView.swift:379–408`) and `settingsButton` (`ContentView.swift:412–443`)
to the existing macOS branch; the platform split and plate drawing go away.
Keep the identifiers and the `Settings` accessibility label exactly as they are.

```swift
/// Native toolbar item. The platform's bar chrome draws the shape; there is
/// deliberately no CardPlate/checkStitchButton here (see SettingsView).
private var createButton: some View {
    Button {
        createChecklist()
    } label: {
        Label("Create checklist", systemImage: "plus")
    }
    .accessibilityIdentifier("createChecklistButton")
}

private var settingsButton: some View {
    Button {
        settingsVM.begin(from: settingsSnapshot())
    } label: {
        Label("Settings", systemImage: "gearshape")
    }
    .accessibilityLabel("Settings")
    .accessibilityIdentifier("settingsButton")
}
```

`createButtonPlacement` (`ContentView.swift:364–371`) stays — the macOS
toolbar still uses `.navigation`.

#### 3. Top clearance shrinks
**File**: `CheckStitch/ContentView.swift`
**Action**: modify

The 100pt inset only existed to clear the floating plates. Replace the
`#if os(iOS)` padding branch in `checklistList` (`ContentView.swift:536–543`)
with the plain macOS value for both platforms:

```swift
.padding(.top, 16)
```

#### 4. Drop the obsolete constant + its pin
**File**: `CheckStitch/CardPlate.swift`
**Action**: modify

Remove `checklistTopMargin` and its doc comment (`CardPlate.swift:12–22`). The
other members stay (still used by `ChecklistSelectionView`,
`ChecklistDetailView`, `emptyState`).

**File**: `CheckStitchTests/CardPlateTests.swift`
**Action**: modify

Remove the `checklistTopMarginClearsThePlateRow` test (`CardPlateTests.swift:30–34`).

### Verification
#### Automated
- [x] `make build` — the iOS/macOS/warnings-as-errors legs compile
- [x] `make test-unit` — `CardPlateTests` green with the removed pin
- [x] `make test-ui` — `createChecklistButton` / `settingsButton` still resolve (identifiers unchanged)

#### Manual
- [ ] `make run` — seeded launch on the iPhone 17 simulator shows **Settings** in the top-leading bar, **Add** in the bottom bar, the old floating plates gone, and no 100pt gap above the card.
- [ ] On the real iPhone Duo outer display (`bash scripts/appstore-screenshots.sh --duo-pose folded iphone-duo`, or `run-devices.sh`): Settings + Add sit in the **vertical bar along the trailing edge**, not top/bottom. If they are still horizontal, add the availability-gated `.axisBehavior(.verticalPreferred)` fallback to each `ToolbarItem`.
- [ ] Pushed `ChecklistDetailView` still shows only its own toolbar (no root items leaking).

---

## Phase 2: Move Edit + New Folder into the top toolbar, delete the header row

Phase 1 leaves Edit in the scroll content. This phase migrates it (and the
edit-mode New Folder action) into the native top toolbar and removes the last
piece of custom chrome.

### Changes

#### 1. Edit toggle becomes a symbol Label
**File**: `CheckStitch/ContentView.swift`
**Action**: modify

`editToggleButton` (`ContentView.swift:447–456`) is text-only today, which
pins it to the horizontal axis. Give it a symbol so `automatic` keeps it
visible in the Duo vertical bar. Keep the identifier; drop the stale "iOS
in-content header row" doc comment.

```swift
/// Shared by the macOS and iOS toolbars. The symbol is what lets the item
/// ride the iPhone Duo vertical bar; the title is what the overflow menu and
/// VoiceOver read.
private var editToggleButton: some View {
    Button {
        withAnimation { isEditing.toggle() }
        if !isEditing {
            draggingChecklistID = nil
            draggingFolderID = nil
        }
    } label: {
        Label(isEditing ? "Done" : "Edit",
              systemImage: isEditing ? "checkmark" : "pencil")
    }
    .accessibilityIdentifier("editChecklistsButton")
}
```

#### 2. Share one New Folder item
**File**: `CheckStitch/ContentView.swift`
**Action**: modify

Extract the inline New Folder button (currently duplicated in the macOS
toolbar at `ContentView.swift:72–78` and the iOS header row at
`ContentView.swift:474–486`) into one computed view and use it in both
toolbars:

```swift
private var newFolderButton: some View {
    Button {
        folderNameInput = ""
        isCreatingFolder = true
    } label: {
        Label("New Folder", systemImage: "folder.badge.plus")
    }
    .accessibilityIdentifier("newFolderButton")
}
```

macOS `.toolbar` becomes `if !listVM.checklists.isEmpty && isEditing { ToolbarItem(placement: .primaryAction) { newFolderButton } }`.

#### 3. iOS toolbar grows the Edit / New Folder items
**File**: `CheckStitch/ContentView.swift`
**Action**: modify

In the Phase 1 iOS `.toolbar` block, add the trailing items; Edit and New
Folder are hidden while the list is empty (mirrors macOS):

```swift
.toolbar {
    if path.isEmpty {
        ToolbarItem(placement: .topBarLeading) { settingsButton }
        if !listVM.checklists.isEmpty {
            ToolbarItem(placement: .topBarTrailing) { editToggleButton }
            if isEditing {
                ToolbarItem(placement: .topBarTrailing) { newFolderButton }
            }
        }
        ToolbarItem(placement: .bottomBar) { createButton }
    }
}
```

#### 4. Delete the in-content header row
**File**: `CheckStitch/ContentView.swift`
**Action**: modify

Remove the whole `#if os(iOS)` `HStack { … New Folder … editToggleButton … }`
header block inside `checklistList` (`ContentView.swift:466–510`), keeping the
`LazyVStack` that follows. The `emptyState` (`ContentView.swift:737–763`)
needs no change: Settings + Add stay in the toolbar, Edit/New Folder are
already gated on non-empty.

### Verification
#### Automated
- [x] `make build`
- [x] `make test-unit`
- [x] `make test-ui` — smoke still sees the identifiers; the `New Folder` flow is exercised by the existing edit-mode UI coverage
- [x] `./scripts/test.sh` — full gate prints `gate: ok`

#### Manual
- [ ] `make run` on the iPhone 17 simulator: top-leading **Settings**; top-trailing **Edit** once the seeded list is non-empty; entering edit mode shows **New Folder** beside it and flips the label to **Done**; **Add** stays in the bottom bar; nothing is drawn inside the scroll content above the card.
- [ ] On the iPhone Duo outer display all four items (Settings, Edit/Done, New Folder when editing, Add) stack in the trailing vertical bar; overflow keeps Settings + Edit visible.
- [ ] Re-run the relevant App Store capture (`bash scripts/appstore-screenshots.sh iphone-duo`) and confirm the outer-portrait shots show the vertical bar (evidence only; no generated PNG is committed).
- [ ] Update the repo-local `AGENTS.md` toolbar/conventions note if it still describes the floating plates.

---

## Out of scope / notes

- No schema, migration, new dependency, or new launch seam.
- `scripts/appstore-screenshots.sh` needs no functional change: `--ui-testing-force-duo-outer`
  only widens the card; the vertical bar is system-driven by using the native
  toolbar, not by a launch argument. Its header comment is the only fixture
  touch-up if it claims the root chrome floats.
- `CheckStitch/DuoOuterPortrait.swift`, `CheckStitchCore/.../ChecklistLayout.swift`,
  `LaunchSeams.swift` are untouched.
