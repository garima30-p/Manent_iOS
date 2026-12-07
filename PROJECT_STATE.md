# Manent project state

Updated 4 December 2026.

## Current phase

Phase 1 corrections continue. Phase 2 is pending user approval.

## Latest implementation

- Added Recording Notice, DEBUG-only simulated capture recovery, date overlay and contacts sheet, staged processing with retry, and a speaker review screen.
- Added the meeting record segments, review controls, linked evidence, private minutes, and simulated recipient selection and sharing. Kept state in `ManentStore`.
- Corrected All Meetings’ route to the Search tab, Vidur’s first evidence route, and part of the Welcome glow treatment.
- Added 15 new simulator PNGs. The [comparison](Reports/Phase-1/UI_COMPARISON.md) and updated visual map retain the previous captures as a baseline.
- Xcode 26.2 built and launched on iPhone 17 Pro, iOS 26.2. Store smoke tests passed for recovery, retry, speaker completion, suggestions, contact scheduling, and local sharing.

## Simulator results

- Verified notice cancel and manual-consent start, date popover presentation, contact selection into the draft, storage alert continue and finish, phone call resume, battery continue, and microphone acknowledgment.
- Verified named speaker then Done, actions review, accepting and dismissing suggestions, keeping minutes private, recipient-sheet presentation, and opening the transcript after minutes failure.
- Calendar selection and scheduling Save, no-sound recovery, additional recovery choices, retry interaction, full record tools, and dark tabs still need runtime checks.

## Known limits

All state is in memory. The app simulates audio, delivery and device interruptions. Storage exhaustion and restart recovery are not implemented. Native controls, notices, playback and nested record destinations still have visual or workflow differences from Figma. Full formal minutes, signing, delivery, Profile and integration variants remain pending. See [the checklist](Reports/Phase-1/FIGMA_RECHECK.md) and [the UI tracker](UI_TRACKER.md).

## Architecture and next work

`ManentApp` injects one observable store. Views keep drafts and presentation state, and persisted demo records are addressed by ID. Run the remaining Phase 1 simulator checks, close per-frame fidelity gaps, and keep Phase 2 pending approval.

## Profile landing correction

Profile now uses the Figma avatar, identity header, stat cards and grouped settings. The displayed numbers come from the demo store. Name and Title and Account are connected. Several nested settings remain pending. The build launched, but the simulator automation did not expose or activate the toolbar avatar.

## Swift source layout

The app target contains 53 Swift files across `App`, `Views`, `Components`, `Navigation`, `Models`, `Store`, and `MockData`. The top-level `DomainModels.swift` is a reference outside the app target. Xcode discovers sources through its synchronized `Manent` folder. This refactor moved existing declarations and widened file-private access where split files share a declaration. Source equivalence and target membership were checked on Windows. The Xcode build and simulator flows have not been rerun for this layout.
