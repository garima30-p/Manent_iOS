# Manent context for a learning assistant

This brief describes the view-oriented refactor based on commit `ba092f7eaa80b7d806bde6e41ed846c04075b66c` on 4 December 2026. The student has studied ManentApp.swift, ManentStore.swift and DemoData.swift and wants to understand the remaining files.

## Actual architecture

Manent is a native SwiftUI iPhone app, Swift 6, minimum iOS 26. ManentApp constructs one @State ManentStore and injects it into SwiftUI. ManentStore is @MainActor @Observable and copies deterministic DemoData fixtures into in-memory values. It owns account, meetings, people, actions, recording metadata, jobs, transcripts, minutes, demo sharing and preferences. Views own drafts and presentation state. Separate Meetings, Actions and Search NavigationStacks carry AppRoute IDs. There are no per-screen ViewModels, runtime repositories, Apple auth, remote clients or data persistence. Root DomainModels.swift is a proposal, not an app target source. @Binding appears in scheduling pickers and explicit getter/setter bindings elsewhere; there is no @Bindable property.

Root selection is account → MainTabs, onboarding completed → Welcome, otherwise Onboarding. Continue changes local page; Skip/Get Started writes completion. Apple and Guest enter the local account directly. Mock Email validates a pending address and fixed code. Sign-out confirms, reseeds most demo state, preserves onboarding and several settings, and routes back to Welcome. Process exit discards runtime changes.

## Relationships and key files

Workspace scopes people, meetings and actions. MeetingParticipant joins meeting and person. Meeting can point to series or a previous meeting. Recording belongs to meeting; job, bookmark and note connect to recording or meeting. SpeakerTrack points to an optional participant, and TranscriptSegment retains track and recording IDs. EvidenceReference refers to segment IDs. MinutesDocument has a current MinutesVersion with embedded sections and possible snapshots. Live actions/decisions are separate arrays. SearchResult carries a typed meeting/action/segment target. These are Swift values and IDs, with no database constraints.

App startup and tab state live in `App/`. The route enum and destination registry live in `Navigation/`. Each major screen, editor and modal has its own file in `Views/`. Shared layout, styling, profile presentation, scheduling pickers and evidence playback live in `Components/`. Models are separated by domain under `Models/`. `Store/ManentStore.swift` and `MockData/DemoData.swift` remain the shared state and fixture entry points.

Runtime substitutes matter. Agenda is stored as a String dictionary, not AgendaItem rows. DemoCaptureSession is the live capture value, not the proposed RecordingSession. Suggestions are strings rather than ActionSuggestion. Photo bytes live in memory rather than Attachment. Sharing stores recipient IDs rather than ShareBatch. Vidur uses local prompt state rather than conversation entities. Many approval, signature, delivery and template types are declared but unused.

## Executable workflows

- ScheduleView owns draft data. A date popover uses bindings and people picker Done commits a draft selection. NewDemoPersonView adds a contact immediately. Save calls schedule, validates date/title/person IDs, then writes meeting, recurrence metadata, joins and agenda. No future dates are generated. Row links to preparation by meeting UUID.
- Notice confirm dismisses before capture starts. beginDemoCapture allows one session. Pause/resume changes timestamp math. Notes, bookmarks and photos edit live session. Minimize keeps it. Finish saves metadata and queues a job. No recording file exists. Import uses an audio picker but retains only simulated metadata.
- View-timed processing generates demo transcript/evidence and a draft. DEBUG failure leaves transcript and resets on Try Again. Speaker assignment changes participant relation, leaves transcript IDs intact, and Done leads to the record. Recovery choices are simulated and cannot alter actual device conditions. There is no durable checkpoint or worker.
- Record review accepts an action suggestion into ActionItem or dismisses it. Decisions can be added or marked reviewed. Edit Minutes changes current draft summary in place. Share saves recipient IDs locally. Keep Private sets a flag. Approval, version freezing, real sharing/export and audio seeking are missing.
- ActionEditor calls saveAction by optional UUID. toggleAction sets/clears completion metadata. Search normalizes a query and scans title/text. Transcript match opens an excerpt; full transcript from Record/Failure can open synthetic evidence playback. Vidur uses simple local fixture logic and links to meeting/action.
- Profile edits Person and photo by current-person ID and has local settings. Avatar opens Account. Unwired settings remain static. Calendar, contacts, notifications, backups, Face ID and actual cloud integrations are absent.

## Evidence and how to teach

Historical simulator runs observed onboarding, guest/email, basic Meetings, schedule popover and attendee selection, notice, selected recovery options, speaker assignment, review, private/share-sheet routes, and opening retained transcript after failure. Store checks covered retry and CRUD. The latest Profile build launched but automation did not reach Profile. There are unverified tabs/variants and no claim of Figma parity. No app changes or new simulator tests were made for the handover.

Use observed source behavior first. Explain the owner of each state field, any guards, the mutation and which body reads it. Distinguish template declarations from implemented code. When discussing production, propose persistence, permission-safe integrations and real authenticated/media processing services as future seams, and keep concrete changes separate from observations.
