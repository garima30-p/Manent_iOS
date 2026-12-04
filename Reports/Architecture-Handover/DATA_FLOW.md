# Data flow and business logic

```mermaid
flowchart LR
    fixtures["DemoData static values"] --> models["Swift structs and UUID links"]
    models --> store["ManentStore in memory"]
    store --> environment["SwiftUI environment"]
    environment --> screen["Feature views"]
    gesture["User action"] --> draft["Local State or Binding"]
    draft --> validate["Save or explicit store method"]
    validate --> store
    store -->|"Observation invalidates reading views"| screen
    screen --> route["Typed AppRoute or modal state"]
    route -->|"Resolve UUID from store"| detail["Destination"]
```

```mermaid
flowchart TD
    saved["Saved recording metadata"] --> queued["Queued job"]
    queued --> viewTask["DemoProcessingView task"]
    viewTask --> tracks["Fixture tracks + transcript + evidence"]
    tracks --> choice{"Forced failure flag?"}
    choice -->|"Yes"| failed["Failed job retains transcript"]
    failed -->|"Try Again"| queued
    choice -->|"No"| minutes["Draft, suggestions and decision"]
    minutes --> speakers["Speaker review if not finished"]
    speakers --> record["Meeting record"]
```

## Swift mechanisms in this repository

- `@State` owns the app store in ManentApp and local flags, queries, selected tabs and paths, picker values, editor drafts and system picker items throughout Features. It tracks a value for the view's identity.
- `@Environment(ManentStore.self)` obtains the concrete injected store in feature views. `@Environment(\.dismiss)` supplies navigation/presentation dismissal. Date and color environment values appear in scheduling and UI. A view does not construct a second store.
- `@Observable` generates access/mutation tracking on ManentStore. Reading observable values during rendering establishes dependencies. Replacing an array value or modifying an element changes observed state. `@MainActor` isolates store calls and mutable state to the main actor.
- `@Binding` explicitly connects start/end dates in `ScheduleDatePicker.swift` to state owned by ScheduleView. ProfileView and capture also construct `Binding(get:set:)` values that call store methods or edit capture state. There is no `@Bindable` declaration in the application source.
- Computed properties include calendar/upcoming/recent, display filters and grouped lists. They are recalculated, not independent databases.
- Closures defer actions or return values to presenters. Examples include RecordingNoticeView.onStart, DemoCaptureView.onFinish, DemoImportView.onFinish, NewDemoPersonView.onSave, MeetingsView.openSearch and generic `@ViewBuilder` content closures.
- `private(set)` allows external reads while restricting writes to the declaring type. Exceptions include public-in-module `capture` and `showDemoProcessingFailure`, which capture controls mutate directly.
- `Entity` refines Identifiable, Codable and Sendable and restricts ID to UUID. `View`, `App`, `ViewModifier`, and `ButtonStyle` provide UI contracts. `View.appDestinations()`, private record styling and profile display-name extensions add behavior. The proposed repository protocols in root DomainModels.swift are outside the target.
- There are no runtime service/repository protocols, dependency container, or persistence adapter. System pickers and speech synthesis are called directly by views. There is no remote processing service.

## Store function reference

All methods below are in `Manent/Store/ManentStore.swift`. `Void` indicates that a rejected guard silently exits unless the caller has separate UI feedback. Entries describe direct effects, with side effects from called methods noted where relevant.

| Function and inputs → result | Reads, guards, writes and caller |
|---|---|
| `DemoCaptureSession.duration(at: Date) → Double` | Reads elapsed and optional resume time. Clamps the running interval to zero. No writes. Used by recording timeline and finish. |
| `DemoCaptureSession.togglePause(at: Date) → Void` | Accumulates duration and clears resumedAt on pause, or sets resumedAt on resume. Used by capture controls and interruption handlers. |
| `init(now: Date = DemoData.now)` | Initializes fixed clock, fixture-backed properties and empty runtime state. Called by ManentApp. |
| `calendar / upcoming / recent` | Derived Gregorian calendar uses fixture zone with GMT fallback. Upcoming filters scheduled and sorts by start. Recent needs actualStart and filters canceled, newest first. No writes. Consumed by scheduling, actions and Meetings. |
| `completeOnboarding() → Void` | Sets onboardingCompleted. Onboarding controls cause AppRootView to show Welcome. |
| `enterDemo(provider: AccountProvider, email: String?) → Void` | Reads workspace and owner ID. Sets active workspace and account. Called by Apple/guest buttons and email verification. No platform auth. |
| `validDemoEmail(_ email: String) → Bool` | Checks two nonempty address parts, no whitespace, and at least two nonempty domain components. No DNS check. Reused by requestDemoCode and contact editor. |
| `requestDemoCode(email: String) → Bool` | Rejected address returns false and leaves pending address untouched. Valid address replaces it. Called by Send Code and Resend. No delivery. |
| `verifyDemoCode(email: String, code: String) → Bool` | Checks exact pending address and fixed code. Success clears pending address and enters the email demo. Failure leaves session unchanged. |
| `signOut() → Void` | Clears account, pending address and active workspace, reseeds fixture records and resets transient arrays/flags. Preserves onboarding and other AppSettings fields. ProfileAccountView confirms first. |
| `meeting(_ id: UUID) → Meeting?` | First matching workspace/ID, including canceled records. Used by record, search, validation and labels. Missing yields nil. |
| `action(_ id: UUID) → ActionItem?` | Workspace/ID first-match lookup. Used by ActionDetailView and reminder guard. |
| `person(_ id: UUID) → Person?` | Workspace/ID lookup. Used across contact/owner/recipient validation, Profile and speaker names. |
| `saveProfile(_ profile: Person, photo: Data?) → Void` | Requires current-person ID, active fixture workspace ID and existing row. Replaces Person and photo. ProfileEditor trims the name before saving. |
| `setMinutesFormat(_ format: String) → Void` | Sets standalone format string. Profile picker supplies choices. No enum validation or template generation. |
| `setAudioQuality(_ quality: String) → Void` | Stores standalone quality label. Does not configure recording. |
| `setKeepsAudio(_ keep: Bool) → Void` | Stores retention choice. No deletion/file operation. |
| `setMinutesLanguage(_ language: String) → Void` | Writes settings language. No translation side effect. |
| `setCalendarEnabled(_ enabled: Bool) → Void` | Writes integration flag only. No Calendar access. |
| `setContactsEnabled(_ enabled: Bool) → Void` | Writes integration flag only. No Contacts access. |
| `setNotificationsEnabled(_ enabled: Bool) → Void` | Writes preference at key enabled. No OS registration. |
| `setBackupEnabled(_ enabled: Bool) → Void` | Writes backup enabled. No data leaves process. |
| `addDemoPerson(name: String, email: String, phone: String?) → UUID?` | Trims name/email; requires name and valid demo email. Returns preexisting ID for case-insensitive duplicate email or appends Person and returns new ID. NewDemoPersonView commits immediately. |
| `actions(for meetingID: UUID) → [ActionItem]` | Filters workspace and meeting. Used by preparation and record. No side effects. |
| `currentMinutes(for meetingID: UUID) → MinutesVersion?` | Requires existing meeting, document, and matching current version/document IDs. Nil if any are missing. Used by record, lists and editor. |
| `recordDemoReminder(for id: UUID) → Void` | Requires open action and a nonself assigned owner. Inserts action ID into remindedActions. Action Detail updates its banner. No network. |
| `toggleAction(_ id: UUID) → Void` | Requires workspace/ID. Flips status; sets/clears completion time and person; updates timestamp using fixed now. Actions list and detail may confirm first. |
| `saveAction(id:title:meetingID:ownerID:dueAt:notes:) → Bool` | Trims title and notes; validates nonempty title and supplied links. With ID, requires existing workspace action and replaces editable fields. Without ID, appends open action. False on guard failure. ActionEditor and suggestion acceptance call it. |
| `schedule(id:title:start:end:repeatFrequency:people:addToCalendar:agenda:previousMeetingID:) → Bool` | Trims title; requires valid interval and known people. An edit requires a scheduled row; create assigns UUID. Writes times, repeat rule, synthetic event ID, participants and agenda; follows previous meeting only on new record. Returns false before writes on validation failure. ScheduleView dismisses on true. |
| `rememberRecordingNoticePreference(_ skip: Bool) → Void` | Writes notice preference. Start in RecordingNoticeView picks whether later sessions show it. |
| `simulateRecordingIssue(_ issue: RecordingIssue, at: Date) → Void` | DEBUG only, requires capture. Pauses phone-call scenario, sets paused elapsed for short/recovered cases, sets issue. No system state touched. |
| `dismissRecordingIssue(resume: Bool, at: Date) → Void` | Clears issue. Optionally resumes if currently paused. Capture recovery actions call it. |
| `discardDemoCapture() → Void` | Drops live capture value. The discard path dismisses the recording view without creating rows. |
| `beginDemoCapture(meetingID: UUID?, title: String) → Void` | Does nothing when capture exists. Otherwise constructs a session. Called from Meetings and preparation after notice as applicable. |
| `finishActiveDemoCapture(asVoiceNote: Bool) → UUID?` | Requires session and successful finishDemoCapture. Passes current elapsed, markers and notes, stores photo by meeting ID, clears capture. Returns meeting ID. If finish rejects, state remains for the caller. |
| `finishDemoCapture(meetingID:title:duration:markers:captures:filename:recordedAt:seriesID:asVoiceNote:) → UUID?` | Requires title and nonnegative duration, with scheduled state for existing meeting. Writes meeting actual dates/state, Recording, Bookmark and MeetingNote rows. Detected via filename, source is microphone or import. Voice note returns without job. Otherwise consumes armed failure into meeting-specific set and enqueues. Capture and Import call it. |
| `updateDemoProcessing(for meetingID: UUID, progress: Double) → Void` | Requires job and meeting; refuses succeeded/failed jobs. Writes running progress/stage, generates fixture transcript at 0.6, and at completion either consumes forced failure or creates draft, decision and suggestions. A completed speaker review bypasses the later pending-review state. Progress is supplied by view, not externally validated. |
| `prepareDemoTranscript(for meetingID: UUID) → Void` | Private; skips when tracks exist or recording missing. Appends three linked synthetic track, segment and evidence rows and attaches two fixture people. Called by progress. No duplicate generation on retry in normal path. |
| `participantForSpeaker(_ personID: UUID, meetingID: UUID) → MeetingParticipant` | Private; finds meeting/person join and changes expected to present or appends a new join. Used by preparation of samples and assignSpeaker. |
| `assignSpeaker(_ speakerID: UUID, to personID: UUID) → Void` | Requires person and track. Updates participant join and track pointer. Does not change transcript IDs/text. Speaker review uses it. |
| `nameForSpeaker(_ speaker: SpeakerTrack) → Person?` | Resolves participant then person; nil for unknown links. Speaker review and transcript render fallback names. |
| `setDemoVoiceMemory(_ enabled: Bool) → Void` | Writes preference only. Used by speaker dialog/Profile. |
| `finishSpeakerReview(for meetingID: UUID) → Void` | Requires processing or pending-review meeting. Inserts completed ID and promotes pending review to recordReady. Speaker Review Done calls it. Still works for unnamed tracks. |
| `resolveSuggestion(_ title: String, meetingID: UUID, accept: Bool) → Void` | Requires current title in per-meeting suggestions. Removes first match; accept delegates to saveAction with demo owner/date. Repeated same-title accept is no-op after removal. |
| `addMeetingDecision(_ title: String, meetingID: UUID, status: DecisionStatus, review: ReviewState) → Void` | Trims title and validates meeting and title. Appends decision with empty evidence. Processing and Add Decision call it. |
| `reviewDecision(_ id: UUID) → Void` | Marks existing decision accepted. Not minutes approval. Decision detail calls it. |
| `keepMinutesPrivate(for meetingID: UUID) → Void` | Requires meeting and inserts ID into privateMinutes. Does not delete any recipient history. |
| `shareDemoMinutes(for meetingID: UUID, recipients: Set<UUID>) → Void` | Requires meeting, nonempty recipients and resolvable emails. Stores sorted person IDs and removes private flag. Does not persist format, render files, or send. |
| `removeDemoMeetingFromLists(_ id: UUID) → Void` | Sets canceled when found. Does not cascade/remove records. Record delete confirmation calls it. |
| `editSummary(for meetingID: UUID, text: String) → Void` | Requires current version. Replaces summary body or inserts section. Updates same version, including blank text if supplied. Editor calls it. |
| `retryDemoProcessing(for meetingID: UUID) → Void` | Finds failed job, resets state/progress/stage/error and increments attempt. View task is keyed by attempt. Transcript and recording remain. |
| `addRecentQuery(_ value: String) → Void` | Trims and rejects empty, deduplicates case-insensitively, prepends and caps five. Search submission and result tap call it. |
| `search(_ value: String) → [SearchResult]` | Trims and rejects empty. Matches meeting/action titles and included transcript text, returns results in three groups. Meeting matches exclude canceled; transcript lookup can still resolve one. No writes. SearchView filters result groups. |

### Business behavior outside the store

- `ActionItem.isOverdue(at:calendar:)` compares calendar days for open due items and never mutates. ActionsView uses that alongside its local filter and today's date. Action completion confirmation lives in the UI.
- `DemoData.id(_:)` creates deterministic fixture UUIDs; private fixture builders derive meeting times and action due dates from fixture clock. No runtime save uses these helpers for newly created records.
- `EmailEntryView.sendCode()` normalizes the form value and performs the route only when the store accepts it. VerifyEmailView handles numeric length, disabled button and incorrect-code feedback.
- `ScheduleDatePicker` calendar binding moves the start date while preserving time and duration on day selection. Time controls bind directly to the draft. `SchedulePeoplePicker.matches(_:)` matches local name/email; its set only replaces the surrounding selection on Done.
- `DemoCaptureView.finish(asVoiceNote:)` delegates store commit then invokes onFinish when appropriate and dismisses. UI binds transcript visibility and appends markers/notes; PhotosPicker loads bytes asynchronously with an 8 MB check. Notice and playback use AVSpeechSynthesizer with bundled/demo text.
- `DemoProcessingView` advances a presentation-bound Task with delay. Cancellation exits quietly. This is neither background execution nor a worker queue.
- `SearchView.category(for:)` maps a target to a result filter and `route(for:)` maps it to the UUID destination. `VidurPreview.ask(_:)` normalizes the question and chooses local fixture evidence/action/no-evidence states with keyword-based conditions. No retrieval model is invoked.

## Exact store signatures

Signatures are listed in source order for lookup. The runtime recovery trigger is compiled in Debug only.

```swift
func duration(at date: Date) -> Double
mutating func togglePause(at date: Date)
init(now: Date = DemoData.now)
func completeOnboarding()
func enterDemo(provider: AccountProvider, email: String? = nil)
static func validDemoEmail(_ email: String) -> Bool
func requestDemoCode(email: String) -> Bool
func verifyDemoCode(email: String, code: String) -> Bool
func signOut()
func meeting(_ id: UUID) -> Meeting?
func action(_ id: UUID) -> ActionItem?
func saveProfile(_ profile: Person, photo: Data?)
func setMinutesFormat(_ format: String)
func setAudioQuality(_ quality: String)
func setKeepsAudio(_ keep: Bool)
func setMinutesLanguage(_ language: String)
func setCalendarEnabled(_ enabled: Bool)
func setContactsEnabled(_ enabled: Bool)
func setNotificationsEnabled(_ enabled: Bool)
func setBackupEnabled(_ enabled: Bool)
func person(_ id: UUID) -> Person?
func addDemoPerson(name: String, email: String, phone: String? = nil) -> UUID?
func actions(for meetingID: UUID) -> [ActionItem]
func currentMinutes(for meetingID: UUID) -> MinutesVersion?
func recordDemoReminder(for id: UUID)
func toggleAction(_ id: UUID)
func saveAction(id: UUID? = nil, title: String, meetingID: UUID?, ownerID: UUID?, dueAt: Date?, notes: String) -> Bool
func schedule(id: UUID? = nil, title: String, start: Date, end: Date, repeatFrequency: RepeatFrequency = .none, people: Set<UUID> = [], addToCalendar: Bool = false, agenda: String = "", previousMeetingID: UUID? = nil) -> Bool
func rememberRecordingNoticePreference(_ skip: Bool)
func simulateRecordingIssue(_ issue: RecordingIssue, at date: Date = .now)
func dismissRecordingIssue(resume: Bool = false, at date: Date = .now)
func discardDemoCapture()
func beginDemoCapture(meetingID: UUID?, title: String)
func finishActiveDemoCapture(asVoiceNote: Bool = false) -> UUID?
func finishDemoCapture(meetingID: UUID?, title: String, duration: Double, markers: [Double], captures: [(text: String, offset: Double)], filename: String? = nil, recordedAt: Date? = nil, seriesID: UUID? = nil, asVoiceNote: Bool = false) -> UUID?
func updateDemoProcessing(for meetingID: UUID, progress: Double)
private func prepareDemoTranscript(for meetingID: UUID)
private func participantForSpeaker(_ personID: UUID, meetingID: UUID) -> MeetingParticipant
func assignSpeaker(_ speakerID: UUID, to personID: UUID)
func nameForSpeaker(_ speaker: SpeakerTrack) -> Person?
func setDemoVoiceMemory(_ enabled: Bool)
func finishSpeakerReview(for meetingID: UUID)
func resolveSuggestion(_ title: String, meetingID: UUID, accept: Bool)
func addMeetingDecision(_ title: String, meetingID: UUID, status: DecisionStatus, review: ReviewState = .accepted)
func reviewDecision(_ id: UUID)
func keepMinutesPrivate(for meetingID: UUID)
func shareDemoMinutes(for meetingID: UUID, recipients: Set<UUID>)
func removeDemoMeetingFromLists(_ id: UUID)
func editSummary(for meetingID: UUID, text: String)
func retryDemoProcessing(for meetingID: UUID)
func addRecentQuery(_ value: String)
func search(_ value: String) -> [SearchResult]
```
