# Learning roadmap

You have already studied ManentApp.swift, ManentStore.swift and DemoData.swift. Keep them nearby while tracing each of the remaining files.

| Stage | Files | Prerequisites and why here | Explain independently afterward |
|---|---|---|---|
| 1. Values and identity | Models/Identity.swift, Meetings.swift, Actions.swift | Struct copies, UUID, Optional, enums and protocol conformance. Everyday screens rely on these. | How a meeting and person are joined and why navigation carries an ID. |
| 2. Root and entry | OnboardingView.swift, WelcomeView.swift and AppRootView.swift | State, environment and conditional body. Start with a small state transition. | Why Not Now replaces Welcome, why validation failure does not push, and what sign-in really sets. |
| 3. Drafts and binding | ScheduleView.swift, ScheduleDatePicker.swift and SchedulePeoplePicker.swift | Binding, date/time, forms and modal lifecycle. | Why cancel drops a draft but a created contact can survive it. |
| 4. CRUD and views | ActionsView.swift and Models/Actions.swift | Local editors, optional inputs, derived filtering and Observation. | How edit preserves identity and completion propagates across two screens. |
| 5. Navigation and search | SearchView.swift, Models/Search.swift and appDestinations | Associated-value enums, derived filtering and optional lookups. | How a UUID match maps to a route and what an excerpt destination cannot do. |
| 6. Capture and tasks | RecordingNoticeView.swift, RecordingRecoveryView.swift, DemoCaptureView.swift and DemoProcessingView.swift and Models/Capture.swift | Closures, elapsed time, async cancellation, full-screen cover and DEBUG flags. | What minimizes versus finishes and how retry is keyed. |
| 7. Speaker and evidence | SpeakerReviewView.swift and capture models | Stable identifiers, foreign-key-like links and provenance. | Why naming a speaker changes a track pointer rather than transcription text. |
| 8. Record and delivery | MeetingRecordView.swift, Models/Minutes.swift and Sharing.swift | Tabs over one store, snapshots vs live rows and mock effects. | Why a reviewed decision is not an approved version and why share does not send. |
| 9. Profile and preferences | ProfileView.swift, Models/Settings.swift and Identity.swift | Derived stats, edit copies, nested settings, confirmation and root reset. | Which values change, which survive sign-out, and which settings only describe intentions. |
| 10. Architecture review | Revisit App, Store and DemoData; read reports and source bundle | Main-actor boundaries, persistence seams and how to read verification. | Explain every mutation in one scenario before proposing a production adapter. |

After each stage, pick one user control and trace its closure until you can name the store field and observing view without referring to the Figma frame.
