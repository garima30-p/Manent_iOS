# Repository and file map

The iOS target follows a view-oriented layout on `refactor/view-oriented-layout`. Xcode synchronizes the entire `Manent/` source folder. The repository-root `DomainModels.swift` remains a reference outside the target. The tree lists all app Swift files and groups image files under the asset catalog.

```text
Manent/
├── App/
│   ├── AppRootView.swift
│   ├── MainTabs.swift
│   └── ManentApp.swift
├── Assets.xcassets/
├── Components/
│   ├── DemoEvidencePlayer.swift
│   ├── EmailLayout.swift
│   ├── EntryArtwork.swift
│   ├── EntryButtonStyle.swift
│   ├── ProfileAvatar.swift
│   ├── ProfileDisplayName.swift
│   ├── ProfileLink.swift
│   ├── ScheduleDatePicker.swift
│   └── SchedulePeoplePicker.swift
├── MockData/
│   └── DemoData.swift
├── Models/
│   ├── Actions.swift
│   ├── Capture.swift
│   ├── Identity.swift
│   ├── Meetings.swift
│   ├── Minutes.swift
│   ├── Search.swift
│   ├── Settings.swift
│   └── Sharing.swift
├── Navigation/
│   ├── AppDestinations.swift
│   └── AppRoute.swift
├── Store/
│   └── ManentStore.swift
└── Views/
    ├── ActionDetailView.swift
    ├── ActionEditor.swift
    ├── ActionsView.swift
    ├── AllMeetingsView.swift
    ├── DemoCaptureView.swift
    ├── DemoImportView.swift
    ├── DemoMinutesSharingView.swift
    ├── DemoProcessingView.swift
    ├── EmailEntryView.swift
    ├── MeetingDecisionEditor.swift
    ├── MeetingDetailView.swift
    ├── MeetingRecordView.swift
    ├── MeetingTranscriptView.swift
    ├── MeetingsView.swift
    ├── MinutesSummaryEditor.swift
    ├── NewDemoPersonView.swift
    ├── OnboardingView.swift
    ├── ProfileAccountView.swift
    ├── ProfileEditor.swift
    ├── ProfileView.swift
    ├── RecordingNoticeView.swift
    ├── RecordingRecoveryView.swift
    ├── ScheduleView.swift
    ├── SearchView.swift
    ├── SpeakerReviewView.swift
    ├── TranscriptDetailView.swift
    ├── VerifyEmailView.swift
    ├── VidurPreview.swift
    └── WelcomeView.swift
```

## Layer responsibilities

| Path | Responsibility |
|---|---|
| `App/ManentApp.swift` | App entry point. Owns the store and injects the store and calendar time zone. |
| `App/AppRootView.swift` | Selects onboarding, Welcome, or the main tabs. |
| `App/MainTabs.swift` | Owns tab selection and the three stack paths. |
| `Navigation/AppRoute.swift` | Typed destination IDs. |
| `Navigation/AppDestinations.swift` | Registers destinations for each stack that calls `appDestinations()`. |
| `Views/` | One major screen, sheet or editor per file. Local helpers remain with the screen that uses them. `MeetingDetailView` selects a screen according to meeting state. |
| `Components/` | Reusable entry layout, button style and artwork, profile display helpers, scheduling pickers and evidence playback. |
| `Assets.xcassets/` | Existing app artwork and image resources. |
| `Manent.xcodeproj/project.pbxproj` | Xcode target, synchronized source group, deployment target and build settings. |

## Old-to-new file mapping

Paths below are relative to the application's `Manent/` folder.

| Original | Current files |
|---|---|
| `App/ManentApp.swift` | `App/ManentApp.swift`, `App/AppRootView.swift`, `Navigation/AppRoute.swift`, `App/MainTabs.swift`, `Navigation/AppDestinations.swift` |
| `Features/ActionsView.swift` | `Views/ActionsView.swift`, `Views/ActionDetailView.swift`, `Views/ActionEditor.swift` |
| `Features/CaptureViews.swift` | `Views/DemoCaptureView.swift`, `Views/DemoImportView.swift`, `Views/DemoProcessingView.swift` |
| `Features/EntryViews.swift` | `Views/OnboardingView.swift`, `Views/WelcomeView.swift`, `Views/EmailEntryView.swift`, `Views/VerifyEmailView.swift`, `Components/EmailLayout.swift`, `Components/EntryButtonStyle.swift`, `Components/EntryArtwork.swift` |
| `Features/MeetingRecordView.swift` | `Views/MeetingRecordView.swift`, `Views/MinutesSummaryEditor.swift`, `Views/MeetingDecisionEditor.swift`, `Views/DemoMinutesSharingView.swift`, `Views/MeetingTranscriptView.swift`, `Components/DemoEvidencePlayer.swift` |
| `Features/MeetingsView.swift` | `Views/MeetingsView.swift`, `Views/AllMeetingsView.swift`, `Views/ScheduleView.swift`, `Views/MeetingDetailView.swift` |
| `Features/ProfileView.swift` | `Views/ProfileView.swift`, `Components/ProfileDisplayName.swift`, `Components/ProfileAvatar.swift`, `Views/ProfileEditor.swift`, `Views/ProfileAccountView.swift` |
| `Features/RecordingNoticeView.swift` | `Views/RecordingNoticeView.swift` |
| `Features/RecordingRecoveryView.swift` | `Views/RecordingRecoveryView.swift` |
| `Features/SchedulePickers.swift` | `Components/ScheduleDatePicker.swift`, `Components/SchedulePeoplePicker.swift`, `Views/NewDemoPersonView.swift` |
| `Features/SearchView.swift` | `Views/SearchView.swift`, `Views/TranscriptDetailView.swift`, `Components/ProfileLink.swift`, `Views/VidurPreview.swift` |
| `Features/SpeakerReviewView.swift` | `Views/SpeakerReviewView.swift` |

## Access adjustments

The following file-scoped declarations became internal because another Swift file now uses them. All other access modifiers retain their original scope.

- Entry screens use `indigo` and `artwork`. Welcome creates `EmailEntryView`, which creates `VerifyEmailView`. Both email screens use `EmailLayout` and `EntryField`.
- Meetings home uses `MeetingListSection` and presents `AllMeetingsView`.
- Profile uses `ProfileAvatar`, presents `ProfileEditor` and `ProfileAccountView`, and shares the `Person.profileDisplayName` extension with these destinations as needed.
- Meeting Record presents `MinutesSummaryEditor`, `MeetingDecisionEditor` and `DemoMinutesSharingView`. Meeting Record and Meeting Transcript both use `DemoEvidencePlayer`.

## Models, store, mock data and repository references

| File or folder | Responsibility and reason | Depends on | Used by |
|---|---|---|---|
| `MockData/DemoData.swift` | Deterministic linked fixtures and clock. | Foundation and domain structs/enums. | Store initialization/reset and some feature defaults and fixture IDs. |
| `Models/Identity.swift` | Entity protocol, account, workspace and person definitions. | Foundation. | All other model domains that conform to Entity and identity-aware views/store. |
| `Models/Meetings.swift` | Meeting, recurrence, participants, agenda and attendance states. | Entity, Foundation, CaptureSource. | Scheduling, store, capture, record and fixtures. |
| `Models/Capture.swift` | Capture state, media, job, evidence, transcript and speaker types. | Entity, Foundation. | Store, fixtures, capture, speaker review, transcript/search and profile. |
| `Models/Actions.swift` | Action, suggestion and assignment shapes and isOverdue. | Entity, Foundation, ReviewState. | Store, Action views, Meeting Record, search and fixtures. |
| `Models/Minutes.swift` | Document/current version, snapshots, sections, templates, decisions. | Entity, Foundation, OrganizationProfile, Attendance/ParticipantRole and ActionStatus. | Store, fixtures, record, playback navigation and search browse. |
| `Models/Search.swift` | SearchScope, SearchTarget/Result and declared Vidur types. | Entity, Foundation. | Search/record UI, store and settings. |
| `Models/Settings.swift` | App preferences, integration flags, backup and notification shapes. | Entity, Foundation, VidurScope. | Store, fixtures, root, notice/profile behavior. |
| `Models/Sharing.swift` | Declares approval, signature, formatted share/delivery, correction. | Entity, Foundation. | Available to compile; current share screen stores recipient UUIDs instead. |
| `Store/ManentStore.swift` | Observable shared state, lookups and mutations, plus live DemoCaptureSession. | Foundation, Observation, DemoData and domain types. | Every feature family, independently of UI presentation. |
| `DomainModels.swift` (root) | Original domain proposal and service contracts. | Foundation and its own declarations. | Handoff reference only. Not a dependency of application source. |
| `AGENTS.md`, `FLOW.md` | Work rules and intended design flows. | Product and Figma documentation. | Maintainers and implementers. |
| `PROJECT_STATE.md`, `PRODUCTION_LOG.md`, `UI_TRACKER.md` | History, current limitations and Figma frame tracking. | Previous implementations and simulator sessions. | Phase planning and verification. |
| `Reports/Phase-1/` | Baseline, correction report, comparison, flow map and capture evidence. | Past simulator walkthroughs and Figma references. | Project readers. No runtime dependency. |

## Reuse and styling

| Component | Inputs and state | Reuse |
|---|---|---|
| EntryButtonStyle | Fill and foreground colors plus system enabled/pressed inputs. No store. | Capsule buttons across entry, capture recovery, notice, speaker review and record. |
| EmailLayout, EntryField, artwork | ViewBuilder field/controls, titles, strings, named images and sizing. Presentational. | Shared by email and OTP or entry artwork. |
| ProfileLink | Stateless avatar image and AppRoute.profile. | Meetings, Actions, Search toolbars. |
| ScheduleView, ScheduleDatePicker, SchedulePeoplePicker, NewDemoPersonView | Schedule receives optional meeting/follow-up and initial data. Date picker uses two bindings. People picker keeps a temporary ID set and search query. New person uses drafts and a callback plus store. | New and edited meetings, follow-up, speaker reassignment/new contact and sharing. |
| ActionEditor | Optional existing action and default IDs. Owns form draft and commits through store. | Actions tab add/edit and record Add Action. |
| RecordingRecoveryView | Issue, display title, continue/finish/keep/delete/check callbacks. No store or independent recovery state. | Recovery overlay over live capture. |
| SpeakerReviewView | Meeting UUID and whether to stay on record. Reads store; local menu/speech/draft presentation. | Processing and pending-review meeting detail. |
| MeetingTranscriptView and DemoEvidencePlayer | Meeting/evidence input; search/filter and local speech player state. | Record More and failure Transcript; record evidence cards and full transcript rows. |
| VidurPreview | Reads store, local query/question/source/action and no-evidence flags. | Meetings, preparation, Actions and record. |
| ProfileAvatar and Profile row/group/stat builders | Inputs are names, image bytes, labels, symbols, colors and case-specific callbacks. Avatar itself is presentational. | Profile landing and Name and Title. |
| appDestinations | View extension registering UUID-driven screens. | Every tab stack and selected nested stacks. |
| recordCard, recording roundButton, meeting cards and status rows | Small local modifiers/builders. Styling and convenience. | Within their feature screens. |

SwiftUI native navigation, lists, sheets, text fields, menus and system colors provide most structure. Feature files layer local spacing, fonts, capsules and indigo accents on top. There is no standalone design-system target. App catalog resources and system symbols render alongside these native components. Helpers that own store access are feature components, while button styles, row layouts and card treatments are presentation only.
