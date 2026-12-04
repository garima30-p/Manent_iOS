# Manent project state

Updated 3 December 2026.

## Current phase

Phase 1 stabilization. Phase 2 is pending user approval.

## Completed and partially implemented

- Xcode 26.2 builds the SwiftUI iPhone target for iOS 26.0 and later. The latest confirmed simulator launch used iPhone 17 Pro running iOS 26.2.
- One observable store supplies mock identity, settings, meeting and participant data, actions, local search, recording metadata and processing state.
- Simulator checks covered onboarding Continue and Get Started, Welcome to email, mail input validation, invalid code, resend, valid code into Meetings, See All, the Create menu, scheduling form states, attendee selection, date page, Up Next, simulated recording controls, and finish through processing.
- Action creation and edit, search, import, reminder, and processing failure/retry were checked in the store. Individual Actions, Search, Vidur, Profile, audio-import and dark tab states still need a simulator walkthrough.
- Phase 1 evidence includes 23 original simulator PNGs and two flow map formats. The tracker records 38 of 266 Figma frames with at least partial implementation.

## Known issues and limitations

- Welcome alignment is centered. Core SVG glow and ring rendering still differs from Figma. Onboarding illustrations, native menu order, modal layouts and software keyboards need fidelity verification.
- Scheduling uses native forms where the prototype shows popovers. Some toolbar controls were visible but absent from the available simulator accessibility tree. The tab bar appeared as one container.
- The mock recording route skips the authored Recording notice and speaker review. Audio import retains metadata only. The file picker, contribution notes, photo states and recovery controls need more tests.
- Minutes and Profile have compact views. Full record sections, settings routes, formal minutes, signing/share/delivery, voice memory, and cloud backup are pending.
- The shared store is in-memory. Signing out resets the demo workspace. Real authentication, recording, email, calendar, AI, and cloud integrations remain outside the mock.
- Xcode emitted an empty dSYM warning for the simulator executable. The shell could not connect to CoreSimulator. Xcode’s native app successfully built and launched the project.

## Architecture

`ManentApp` owns and injects `ManentStore`. Independent navigation stacks carry record IDs. Draft values stay local to a view until Save. Models are grouped by domain. Deterministic data lives in `DemoData.swift`. The Figma design and its authored prototype reactions are the UI reference. Record missing or inaccessible connections before implementing a new route.

## Next work

Complete the remaining Phase 1 interactions and capture states, starting with save, Actions/Search navigation, dark tabs, software keyboard screenshots, and the recording notice. Resolve the outstanding per-frame differences in [UI_TRACKER.md](UI_TRACKER.md) and [UI_COMPARISON.md](Reports/Phase-1/UI_COMPARISON.md). Keep Phase 2 pending approval.
