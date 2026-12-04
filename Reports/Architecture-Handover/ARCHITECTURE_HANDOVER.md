# Manent technical architecture and handover

The view-oriented refactor separates the entry point, root view and tabs in `App/`, route IDs and registration in `Navigation/`, screens and editors in `Views/`, and shared UI in `Components/`. See the [file map](FILE_MAP.md) for the full tree, migration and access changes.

Updated 4 December 2026 on `refactor/view-oriented-layout`, based on `ba092f7eaa80b7d806bde6e41ed846c04075b66c`. The refactor moved declarations and adjusted cross-file visibility. The [verification section](IMPLEMENTATION_STATUS.md#view-oriented-refactor-verification) separates this branch's checks from the earlier Phase 1 evidence.

## How to use this handover

Start here and use [the file map](FILE_MAP.md) to find the code. [Data models](DATA_MODELS.md) describes each declaration and key. [Data flow](DATA_FLOW.md) includes the complete store function reference. [Navigation](NAVIGATION_FLOW.md) and [feature flows](FEATURE_FLOW.md) trace actual controls. [Implementation status](IMPLEMENTATION_STATUS.md) separates recorded simulator evidence from current source. [Source bundle](SOURCE_BUNDLE.md) is the exact app-target snapshot. [The study sequence](LEARNING_ROADMAP.md) builds on the three files already studied. [Manent context](MANENT_CONTEXT.md) stands alone for another assistant.

## Execution from launch to sign-out

`Manent.xcodeproj` has one iPhone app target, Swift 6, iOS 26 minimum, and synchronized source membership under `Manent/`. The root-level `DomainModels.swift` is a proposal, outside that target. The app uses Foundation, SwiftUI, Observation, UniformTypeIdentifiers, PhotosUI, and AVFoundation. No external package or backend client is configured in the project file.

`Manent/App/ManentApp.swift` owns one store for the scene. The essential source is below.

```swift
@main
struct ManentApp: App {
    @State private var store = ManentStore()

    var body: some Scene {
        WindowGroup {
            AppRootView()
                .environment(store)
                .environment(\.timeZone, store.calendar.timeZone)
        }
    }
}
```

1. Instantiating `ManentStore(now:)` uses the fixed `DemoData.now` by default. Stored property initializers read `DemoData.settings`, workspace, roster, meetings, decisions and actions and seed the linked transcript/minutes graph. Static fixtures initialize when first read. The store receives value copies and containers for the mutable runtime state. It has no disk bootstrap.
2. `AppRootView` selects `MainTabs` when `account != nil`, `WelcomeView` when onboarding is complete and no account exists, and `OnboardingView` otherwise. Initially both conditions are false. In `Views/OnboardingView.swift`, Continue advances the local onboarding page. Skip/Get Started call `completeOnboarding()`, which changes `settings.onboardingCompleted`.
3. Welcome’s Apple and Not Now buttons call `enterDemo(provider:)`; membership is simulated. Email pushes `EmailEntryView`. `sendCode()` asks the store to validate and remember the address. A successful request sets `requestedEmail` and pushes `VerifyEmailView`. `verifyDemoCode(email:code:)` matches the pending address and fixed synthetic code, clears the pending address, and calls `enterDemo(provider: .email, email: email)`.
4. `enterDemo` writes `settings.activeWorkspaceID` and an account using the workspace owner UUID. Root observation then renders `MainTabs`. The tab view starts on Meetings and creates independent meeting, action and search path state. Each stack uses `appDestinations()` to resolve `AppRoute.meeting`, `.action`, `.transcript` or `.profile`.
5. Row links push typed IDs. Independent state drives modal options. `dismiss()` closes the nearest presentation or stack entry. Closing Recording Notice runs the presenter's `onDismiss` callback. Only the Start path sets the launch flag; cancellation leaves capture nil. Capture completion uses a returned meeting UUID or a change to the visible meeting’s state. Details are in [navigation](NAVIGATION_FLOW.md).
6. `ProfileAccountView` confirms Sign Out and invokes `signOut()`. The store clears the account and pending email, detaches the active-workspace flag, restores fixture collections and clears capture, jobs, shares, reminders and profile photo. It resets several standalone Profile controls. It does **not** replace the entire `AppSettings` value: onboarding and other settings survive sign-out in this process. With onboarding complete, the root returns to Welcome. Destroying the process loses all runtime changes.

```swift
if store.account != nil {
    MainTabs()
} else if store.settings.onboardingCompleted {
    WelcomeView()
} else {
    OnboardingView()
}
```

## Assessment

### Observed architecture

- SwiftUI declarative views over one `@MainActor @Observable` application store. This is centralized state management with local presentation/draft state. It is not classical MVC and there are no per-screen MVVM view models. A few views contain substantial interaction and presentation logic.
- Environment injection supplies a concrete store. The injectable clock is the `now` initializer parameter. Actual capture elapsed time uses `Date.now`; scheduling, fixture dates and many demo writes use the fixed clock.
- Plain structs and enums use value semantics. IDs connect arrays. Views can resolve the current value by ID and display it without owning a second committed copy. The store owns committed runtime values, while presentation flags, drafts and occasional picker copies remain local.
- The store is responsible for identity, contacts, scheduling, capture, jobs, transcripts, minutes, decisions, actions, search, sharing and settings. It is an effective prototype boundary but a broad unit to test or replace.
- Root documentation has three kinds of claims. FLOW.md and DomainModels.swift describe design or intended contracts. The UI tracker and Phase 1 reports document historical work and observed paths. Current source governs what exists now.

### Integrity and scale limits found in source

- Fixed account ID and one fixed workspace fixture do not enforce tenant isolation or real authorization. Most store lookups scope by workspace, but some internal paths use first-match IDs and the single-workspace assumption. There is no persistence, encryption, migration, Keychain/session validation, permission request layer, deployment configuration for integrations or real delivery.
- A canceled meeting is excluded from upcoming/recent and matching meeting search results, but soft deletion preserves references. Transcript search calls `meeting(id)`, which can still resolve a canceled meeting. Actions linked to it can remain visible.
- The source uses first-match array searches, then array sorting or scans. Growth means repeated linear joins and synchronous search on the UI actor. Processing is a view task, can be canceled when the view disappears, and is not a global queue.
- Several structures overlap intentionally for Phase 1. Live agendas use strings rather than AgendaItem. Live capture uses DemoCaptureSession rather than RecordingSession. Suggestions use strings rather than ActionSuggestion. Sharing uses meeting-to-person IDs rather than ShareBatch. Photos are byte dictionaries, not Attachment rows. Minutes snapshots exist as declared types but generated drafts use live linked data for decisions and actions. Some fields duplicate meeting/recording IDs on related structs without FK constraints.
- `editSummary` mutates the current version in place. Selecting a share format influences confirmation copy, and the recorded share state does not retain that format. Keep Private inserts a flag. It does not erase previously recorded recipient IDs.
- Contacts added inside a picker are committed immediately even if the outer scope is later canceled. `saveProfile` checks identity and workspace, while the editor mainly guards a nonblank name. Some parent links, date validity and evidence consistency rely on the screens or trusted demo fixtures.
- Photos selected by PhotosUI are held in memory with a size guard. Import keeps file-name and date metadata, with zero-length synthetic recording data for the import path. Speech synthesis on disclosed sample text is local playback behavior, not original audio or speech-to-text.

### Recommendations for a later phase

Keep the domain structs, ID-based routes, draft flow and views that already render from store state where their contracts fit. Introduce testable boundaries when real I/O is added. First define commit/rollback rules and persistence, then extract recording, processing, identity and integrations as real services. Keep stores/adapters injectable for scriptable testing. Preserve the distinction between a durable record, a transient draft, and rendered view state.

## From mock to production

| Workstream | Current behavior | Keep and change |
|---|---|---|
| Persistence | Fixture-derived arrays, dictionaries and bytes in memory | Keep stable IDs and draft editing. Add local storage, schema migration, file protection, indexes, transactions, recovery and explicit delete/cascade rules. |
| Authentication | Demo flag, validation, pending email and fixed code | Keep root gating. Replace explicit demo calls with authenticated provider flow, verified challenges and protected token storage. |
| Recording | Timer, synthetic issues, saved metadata, selected photo bytes | Keep UI state concepts. Introduce an audio session/recorder, permissions, checkpoints, real event handling, file ownership and durable resume/finalize. |
| Import | System picker with audio filter, local filename form | Keep picker and draft. Read security-scoped files correctly, validate metadata, copy into managed storage and register a job. |
| Speech-to-text and speakers | Three fixture lines, positions and sample tracks | Keep transcript IDs and assignment UI. Use real segment timings, diarization, consent, and explicit uncertainty. Preserve corrections across reprocessing. |
| Minutes and evidence | View-timed job, fixture summary/decision/suggestions, UUID source links | Keep review interfaces and evidence provenance. Introduce job persistence, idempotent worker outputs, access checks, verified citations, draft/revision policy and export rendering. |
| Search and Vidur | Linear matching and local keyword-conditioned answer UI | Keep SearchTarget and ID navigation. Add a workspace-scoped index, evidence retrieval, answer grounding, incremental updates and privacy rules. |
| Sharing | Recipient picker, presentation choice and in-memory recipient IDs | Keep review of recipients. Add real generated artifacts, persisted share/format/delivery state, authorization and explicit delivery results. |
| Notifications | Reminder ID, preference flag | Add notification scheduling and authorization. No current platform dispatcher. |
| Calendar and contacts | Local contact list, flags and synthetic calendar event IDs | Connect authorized system APIs with user permission. Handle denial and reconcile identifiers instead of assuming availability. |
| Backup and synchronization | Backup toggle only | Add encrypted durable backup, version IDs, merge policy, restore test and deletion semantics. |
| Profile and settings | Local Person edits, photo bytes and prefs | Keep draft/commit design. Add appropriate persistence and account-specific ownership. Signature, Face ID, export and data deletion require distinct implementations. |

No production transition described here was implemented during this handover.
