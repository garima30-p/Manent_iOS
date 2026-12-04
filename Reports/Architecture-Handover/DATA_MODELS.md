# Data models and entity relationships

Every declaration below is from the application target. A mutable Swift struct is a value. Live values are normally held in store arrays, and draft copies can live in a view. Nothing here is persisted across process launches. `Codable` supplies encoding/decoding capability. `Entity` supplies a UUID identity contract without uniqueness or referential enforcement.

## `Manent/Models/Actions.swift`

### ActionStatus

Value cases used by the domain declarations or feature logic. A declared case alone does not imply a working transition.

```swift
enum ActionStatus: String, Codable, Sendable {
    case open, done
}
```

### AssignmentState

Value cases used by the domain declarations or feature logic. A declared case alone does not imply a working transition.

```swift
enum AssignmentState: String, Codable, Sendable {
    case pending, confirmed, correctionRequested
}
```

### ActionItem

Seeded or created by saveAction and suggested-action acceptance. saveAction edits, toggleAction completes/reopens. Actions, Meetings, Search, Profile and Vidur query it.

```swift
struct ActionItem: Entity {
    var id: UUID
    var workspaceID: UUID
    var meetingID: UUID?
    var decisionID: UUID?
    var agendaItemID: UUID?
    var title: String
    var ownerID: UUID?
    var assignedByID: UUID
    var dueAt: Date?
    var status: ActionStatus
    var completedAt: Date?
    var completedByID: UUID?
    var notes: String?
    var evidenceIDs: [UUID]
    var createdAt: Date
    var updatedAt: Date
    func isOverdue(at now: Date, calendar: Calendar = .current) -> Bool {
        guard status == .open, let dueAt else { return false }
        return calendar.startOfDay(for: dueAt) < calendar.startOfDay(for: now)
    }
}
```

### ActionSuggestion

Declared proposal model. Runtime suggestions are meeting-scoped title strings, consumed by MeetingRecordView.

```swift
struct ActionSuggestion: Entity {
    var id: UUID
    var meetingID: UUID
    var proposedTitle: String
    var proposedOwnerID: UUID?
    var dueAt: Date?
    var agendaItemID: UUID?
    var evidenceIDs: [UUID]
    var review: ReviewState
    var acceptedActionID: UUID?
}
```

### AssignmentResponse

Declared action recipient response. No delivery response is recorded in the runtime.

```swift
struct AssignmentResponse: Entity {
    var id: UUID
    var actionID: UUID
    var recipientID: UUID
    var shareBatchID: UUID
    var state: AssignmentState
    var message: String?
    var respondedAt: Date?
}
```


## `Manent/Models/Capture.swift`

### CaptureSource

Value cases used by the domain declarations or feature logic. A declared case alone does not imply a working transition.

```swift
enum CaptureSource: String, Codable, Sendable {
    case microphone, importedAudio, notesOnly
}
```

### CaptureState

Value cases used by the domain declarations or feature logic. A declared case alone does not imply a working transition.

```swift
enum CaptureState: String, Codable, Sendable {
    case preparing, recording, paused, interrupted, finishing, saved, failed
}
```

### RecordingIssue

Value cases used by the domain declarations or feature logic. A declared case alone does not imply a working transition.

```swift
enum RecordingIssue: String, Codable, Sendable {
    case phoneCall, microphoneChanged, noSound, lowBattery, lowStorage, veryShort, recoveredAfterClose, unavailable
}
```

### JobState

Value cases used by the domain declarations or feature logic. A declared case alone does not imply a working transition.

```swift
enum JobState: String, Codable, Sendable {
    case queued, running, succeeded, failed, cancelled
}
```

### JobStage

Value cases used by the domain declarations or feature logic. A declared case alone does not imply a working transition.

```swift
enum JobStage: String, Codable, Sendable {
    case transcription, speakerIdentification, minutesGeneration
}
```

### Recording

Seeded by DemoData and appended by finishDemoCapture. Processing, Profile and the transcript graph use metadata. No captured audio file is written.

```swift
struct Recording: Entity {
    var id: UUID
    var meetingID: UUID
    var source: CaptureSource
    var relativeFilePath: String?
    var originalFilename: String?
    var durationSeconds: Double
    var byteCount: Int64
    var recordedAt: Date
    var audioDeletedAt: Date?
}
```

### RecordingSession

Declared session model with entity links. DemoCaptureSession is the runtime representation.

```swift
struct RecordingSession: Entity {
    var id: UUID
    var meetingID: UUID
    var recordingID: UUID
    var state: CaptureState
    var elapsedSeconds: Double
    var transcriptVisible: Bool
    var startedAt: Date
    var lastCheckpointAt: Date?
}
```

### RecordingEvent

Declared incident log tied to RecordingSession. The demo keeps one issue on DemoCaptureSession.

```swift
struct RecordingEvent: Entity {
    var id: UUID
    var sessionID: UUID
    var issue: RecordingIssue
    var occurredAt: Date
    var offsetSeconds: Double
    var resolvedAt: Date?
}
```

### Bookmark

Created by finishDemoCapture from live offsets. Runtime draft markers render on the capture screen. Saved items are retained in memory without a standalone browser.

```swift
struct Bookmark: Entity {
    var id: UUID
    var recordingID: UUID
    var offsetSeconds: Double
    var label: String?
}
```

### MeetingNote

Constructed from capture drafts on finish. The store reads stored notes when it constructs a minutes section.

```swift
struct MeetingNote: Entity {
    var id: UUID
    var meetingID: UUID
    var recordingID: UUID?
    var offsetSeconds: Double?
    var authorID: UUID?
    var text: String
    var createdAt: Date
}
```

### Attachment

Declared metadata for meeting/note/recording attachments. Photos use raw Data on the live session and capturePhotos in the store instead.

```swift
struct Attachment: Entity {
    var id: UUID
    var meetingID: UUID
    var noteID: UUID?
    var recordingID: UUID?
    var offsetSeconds: Double?
    var relativePath: String
    var mimeType: String
    var createdAt: Date
}
```

### ProcessingJob

Queued by capture/import, advanced by updateDemoProcessing, reset by retryDemoProcessing. MeetingDetailView and DemoProcessingView consume it.

```swift
struct ProcessingJob: Entity {
    var id: UUID
    var meetingID: UUID
    var recordingID: UUID?
    var stage: JobStage
    var state: JobState
    var progress: Double
    var failureMessage: String?
    var attempt: Int
}
```

### SpeakerTrack

One fixture and additional tracks from prepareDemoTranscript. assignSpeaker changes participantID. SpeakerReviewView and transcript display use it.

```swift
struct SpeakerTrack: Entity {
    var id: UUID
    var recordingID: UUID
    var meetingID: UUID
    var label: String
    var participantID: UUID?
    var excluded: Bool
    var suggestedPersonID: UUID?
    var confidence: Double?
}
```

### VoiceMemory

Declared per-person reference. The app only changes AppSettings.rememberVoices.

```swift
struct VoiceMemory: Entity {
    var id: UUID
    var workspaceID: UUID
    var personID: UUID
    var localReference: String
    var consentedAt: Date
    var lastUsedAt: Date?
}
```

### TranscriptSegment

Seeded and appended by prepareDemoTranscript. Search, speaker review and transcript views read it. Renaming speakers changes the track, leaving segment identity intact.

```swift
struct TranscriptSegment: Entity {
    var id: UUID
    var meetingID: UUID
    var recordingID: UUID
    var speakerTrackID: UUID
    var startSeconds: Double
    var endSeconds: Double
    var text: String
    var unclear: Bool
    var excluded: Bool
}
```

### EvidenceReference

Seeded and generated alongside transcript lines. Consumed by the record, transcript player, action details and Vidur. segmentIDs link back to transcript text.

```swift
struct EvidenceReference: Entity {
    var id: UUID
    var meetingID: UUID
    var recordingID: UUID
    var segmentIDs: [UUID]
    var startSeconds: Double
    var endSeconds: Double
    var excerpt: String
}
```


## `Manent/Models/Identity.swift`

### Entity

Shared identity and conformance contract.

```swift
protocol Entity: Identifiable, Codable, Sendable where ID == UUID {}
```

### AccountProvider

Value cases used by the domain declarations or feature logic. A declared case alone does not imply a working transition.

```swift
enum AccountProvider: String, Codable, Sendable {
    case guest, apple, email
}
```

### WorkspaceKind

Value cases used by the domain declarations or feature logic. A declared case alone does not imply a working transition.

```swift
enum WorkspaceKind: String, Codable, Sendable {
    case personal, organization
}
```

### UserAccount

Live demo session, created by enterDemo and removed by signOut. AppRootView uses its presence. ProfileAccountView reads email. Workspace.ownerAccountID is reused as the demo account UUID.

```swift
struct UserAccount: Entity {
    var id: UUID
    var provider: AccountProvider
    var email: String?
    var deletionRequestedAt: Date?
}
```

### UserProfile

Declared account-to-person profile link. The live Profile edits Person and a store photo buffer. No UserProfile instances are created.

```swift
struct UserProfile: Entity {
    var id: UUID
    var accountID: UUID
    var personID: UUID
    var name: String
    var title: String
    var avatarAsset: String?
}
```

### Workspace

One immutable store fixture from DemoData. Acts as the identity scope for meetings, people, actions and local lookup. Profile displays the workspace name.

```swift
struct Workspace: Entity {
    var id: UUID
    var name: String
    var kind: WorkspaceKind
    var organizationID: UUID?
    var ownerAccountID: UUID
}
```

### OrganizationProfile

Declared organization metadata and template reference. No organization fixture or editor is wired. A minutes version may contain a value snapshot of it.

```swift
struct OrganizationProfile: Entity {
    var id: UUID
    var workspaceID: UUID
    var name: String
    var address: String?
    var logoAsset: String?
    var letterheadText: String?
    var defaultTemplateID: UUID?
}
```

### Person

Fixture roster plus contacts appended by addDemoPerson. saveProfile replaces the current-person value. Scheduling, record People, speaker review, Actions, sharing and Profile resolve person IDs.

```swift
struct Person: Entity {
    var id: UUID
    var workspaceID: UUID
    var name: String
    var email: String?
    var title: String?
    var avatarAsset: String?
    var colorToken: String?
    var contactIdentifier: String?
    var phone: String?
    var prefix: String?
    var designation: String?
    var directorID: String?
}
```


## `Manent/Models/Meetings.swift`

### Attendance

Value cases used by the domain declarations or feature logic. A declared case alone does not imply a working transition.

```swift
enum Attendance: String, Codable, Sendable {
    case expected, present, absent, onLeave
}
```

### ParticipantRole

Value cases used by the domain declarations or feature logic. A declared case alone does not imply a working transition.

```swift
enum ParticipantRole: String, Codable, Sendable {
    case chairperson, coordinator, member, invitee, secretary, guest
}
```

### RepeatFrequency

Value cases used by the domain declarations or feature logic. A declared case alone does not imply a working transition.

```swift
enum RepeatFrequency: String, Codable, Sendable {
    case none, daily, weekly, monthly, yearly, custom
}
```

### MeetingState

Value cases used by the domain declarations or feature logic. A declared case alone does not imply a working transition.

```swift
enum MeetingState: String, Codable, Sendable {
    case scheduled, recording, processing, needsSpeakerReview, recordReady, cancelled
}
```

### RecurrenceRule

Embedded meeting or series value. DemoData and schedule construct it. Meetings and record headers show repetition. It does not generate future occurrences.

```swift
struct RecurrenceRule: Codable, Sendable {
    var frequency: RepeatFrequency
    var interval: Int
    var weekdays: [Int]
    var endsAt: Date?
    var timeZoneID: String
}
```

### MeetingSeries

One static DemoData series, read by Import and Search. Meetings may carry a series UUID.

```swift
struct MeetingSeries: Entity {
    var id: UUID
    var workspaceID: UUID
    var title: String
    var colorToken: String
    var recurrence: RecurrenceRule?
    var archived: Bool
}
```

### Meeting

DemoData creates initial rows. schedule creates or edits scheduled rows. finishDemoCapture adds a row or promotes an existing scheduled meeting. Processing, speaker review and soft deletion change state. Meetings, record, Search and Profile read it.

```swift
struct Meeting: Entity {
    var id: UUID
    var workspaceID: UUID
    var seriesID: UUID?
    var previousMeetingID: UUID?
    var title: String
    var scheduledStart: Date?
    var scheduledEnd: Date?
    var actualStart: Date?
    var actualEnd: Date?
    var timeZoneID: String
    var location: String?
    var coordinatorID: UUID?
    var calendarEventID: String?
    var recurrence: RecurrenceRule?
    var state: MeetingState
    var source: CaptureSource
    var templateID: UUID?
    var createdAt: Date
    var updatedAt: Date
}
```

### MeetingParticipant

Join between Meeting and Person. Seeded, reconciled by schedule, and created or marked present by participantForSpeaker. Preparation, people sheet, record and sharing consume it.

```swift
struct MeetingParticipant: Entity {
    var id: UUID
    var meetingID: UUID
    var personID: UUID
    var role: ParticipantRole
    var attendance: Attendance
}
```

### AgendaItem

Declared structured agenda. The app instead stores newline-delimited strings in meetingAgendas keyed by meeting UUID.

```swift
struct AgendaItem: Entity {
    var id: UUID
    var meetingID: UUID
    var title: String
    var notes: String?
    var order: Int
}
```


## `Manent/Models/Minutes.swift`

### DecisionStatus

Value cases used by the domain declarations or feature logic. A declared case alone does not imply a working transition.

```swift
enum DecisionStatus: String, Codable, Sendable {
    case agreed, deferred, rejected, proposed
}
```

### ReviewState

Value cases used by the domain declarations or feature logic. A declared case alone does not imply a working transition.

```swift
enum ReviewState: String, Codable, Sendable {
    case suggested, accepted, dismissed
}
```

### TemplateKind

Value cases used by the domain declarations or feature logic. A declared case alone does not imply a working transition.

```swift
enum TemplateKind: String, Codable, Sendable {
    case corporateIndia, boardSS1, generalSS2, projectReview
}
```

### VersionState

Value cases used by the domain declarations or feature logic. A declared case alone does not imply a working transition.

```swift
enum VersionState: String, Codable, Sendable {
    case draft, reviewed, signed
}
```

### MinutesSection

Seeded or assembled during processing. editSummary updates or inserts one. Record, editor and formal preview consume embedded values.

```swift
struct MinutesSection: Entity {
    var id: UUID
    var key: String
    var title: String
    var body: String
    var order: Int
    var evidenceIDs: [UUID]
}
```

### TemplateSection

Declared section structure for MinutesTemplate. No template renderer instantiates it in the live flow.

```swift
struct TemplateSection: Entity {
    var id: UUID
    var key: String
    var title: String
    var order: Int
    var enabled: Bool
    var wording: String?
}
```

### MinutesTemplate

Declared workspace-scoped template. Profile format is a string rather than a template reference.

```swift
struct MinutesTemplate: Entity {
    var id: UUID
    var workspaceID: UUID
    var kind: TemplateKind
    var name: String
    var sections: [TemplateSection]
}
```

### MinutesDocument

Fixture or newly created processing result linking a meeting and current version. Read by store lookup.

```swift
struct MinutesDocument: Entity {
    var id: UUID
    var meetingID: UUID
    var currentVersionID: UUID
    var documentNumber: String?
}
```

### AttendanceSnapshot

Declared embedded snapshot. Generated draft versions initialize attendance to an empty array.

```swift
struct AttendanceSnapshot: Codable, Sendable {
    var personID: UUID
    var name: String
    var role: ParticipantRole
    var attendance: Attendance
}
```

### DecisionSnapshot

Declared embedded snapshot of a decision. Generated versions initialize decisions to an empty array. Live record decisions use MeetingDecision.

```swift
struct DecisionSnapshot: Codable, Sendable {
    var decisionID: UUID
    var text: String
    var status: DecisionStatus
    var rationale: String?
    var evidenceIDs: [UUID]
}
```

### ActionSnapshot

Declared embedded snapshot of an action. Generated versions initialize actions to an empty array. Live record actions use ActionItem.

```swift
struct ActionSnapshot: Codable, Sendable {
    var actionID: UUID
    var title: String
    var ownerName: String?
    var dueAt: Date?
    var status: ActionStatus
}
```

### MinutesVersion

Seeded draft or version 1 produced by processing. editSummary mutates the existing version. Record and formal preview read it. No append-only version or signing flow.

```swift
struct MinutesVersion: Entity {
    var id: UUID
    var documentID: UUID
    var number: Int
    var parentVersionID: UUID?
    var state: VersionState
    var sections: [MinutesSection]
    var attendance: [AttendanceSnapshot]
    var decisions: [DecisionSnapshot]
    var actions: [ActionSnapshot]
    var template: MinutesTemplate?
    var meetingTitle: String
    var organization: OrganizationProfile?
    var createdAt: Date
    var createdBy: UUID
    var amendmentReason: String?
    var signatureID: UUID?
    var frozenAt: Date?
}
```

### MeetingDecision

Seeded, created by processing or Decision Add, and marked accepted by reviewDecision. Meeting Record and Search browse use it.

```swift
struct MeetingDecision: Entity {
    var id: UUID
    var meetingID: UUID
    var agendaItemID: UUID?
    var text: String
    var rationale: String?
    var status: DecisionStatus
    var review: ReviewState
    var decidedByID: UUID?
    var decidedAt: Date?
    var evidenceIDs: [UUID]
    var updatedAt: Date
}
```


## `Manent/Models/Search.swift`

### SearchScope

Value cases used by the domain declarations or feature logic. A declared case alone does not imply a working transition.

```swift
enum SearchScope: String, Codable, Sendable, CaseIterable {
    case all, meetings, transcripts, actions
}
```

### VidurScope

Value cases used by the domain declarations or feature logic. A declared case alone does not imply a working transition.

```swift
enum VidurScope: String, Codable, Sendable {
    case allMeetings, thisMeeting, thisMeetingAndSeries
}
```

### MessageRole

Value cases used by the domain declarations or feature logic. A declared case alone does not imply a working transition.

```swift
enum MessageRole: String, Codable, Sendable {
    case user, assistant
}
```

### VidurConversation

Declared scoped conversation. VidurPreview holds transient question state locally.

```swift
struct VidurConversation: Entity {
    var id: UUID
    var workspaceID: UUID
    var scope: VidurScope
    var meetingID: UUID?
    var createdAt: Date
}
```

### VidurMessage

Declared message and evidence links. VidurPreview does not instantiate a message history.

```swift
struct VidurMessage: Entity {
    var id: UUID
    var conversationID: UUID
    var role: MessageRole
    var text: String
    var evidenceIDs: [UUID]
    var relatedPersonIDs: [UUID]
    var relatedActionIDs: [UUID]
    var createdAt: Date
    var noEvidence: Bool
}
```

### SearchTarget

Value cases used by the domain declarations or feature logic. A declared case alone does not imply a working transition.

```swift
enum SearchTarget: Codable, Sendable {
    case meeting(UUID), transcript(meetingID: UUID, segmentID: UUID), action(UUID)
}
```

### SearchResult

Computed on every search call from title or transcript matches. Uses the matched entity UUID and an associated-value SearchTarget. SearchView reads it and converts target to AppRoute.

```swift
struct SearchResult: Entity {
    var id: UUID
    var target: SearchTarget
    var title: String
    var excerpt: String?
    var evidenceID: UUID?
}
```


## `Manent/Models/Settings.swift`

### PermissionState

Value cases used by the domain declarations or feature logic. A declared case alone does not imply a working transition.

```swift
enum PermissionState: String, Codable, Sendable {
    case unknown, granted, denied, restricted
}
```

### NotificationTarget

Value cases used by the domain declarations or feature logic. A declared case alone does not imply a working transition.

```swift
enum NotificationTarget: Codable, Sendable {
    case meeting(UUID), action(UUID), approval(UUID), delivery(UUID)
}
```

### AppNotification

Declared typed notification. No runtime notification store or dispatcher.

```swift
struct AppNotification: Entity {
    var id: UUID
    var workspaceID: UUID
    var title: String
    var body: String
    var target: NotificationTarget
    var createdAt: Date
    var readAt: Date?
}
```

### BackupSettings

Embedded AppSettings value seeded by DemoData. setBackupEnabled changes enabled only. Profile consumes the toggle.

```swift
struct BackupSettings: Codable, Sendable {
    var enabled: Bool
    var includeAudio: Bool
    var wifiOnly: Bool
    var lastBackupAt: Date?
    var lastBackupBytes: Int64?
}
```

### IntegrationState

Embedded AppSettings value. Profile setters change calendarEnabled and contactsEnabled. Permission fields are not connected to platform authorization.

```swift
struct IntegrationState: Codable, Sendable {
    var microphone: PermissionState
    var calendar: PermissionState
    var contacts: PermissionState
    var notifications: PermissionState
    var calendarEnabled: Bool
    var contactsEnabled: Bool
}
```

### AppSettings

DemoData value copied into store. Onboarding, session workspace and selected preferences are modified by store methods. Profile and root consume it.

```swift
struct AppSettings: Codable, Sendable {
    var onboardingCompleted: Bool
    var activeWorkspaceID: UUID?
    var minutesLanguage: String
    var audioRetentionDays: Int?
    var rememberVoices: Bool
    var vidurModel: String
    var vidurAnswerLength: String
    var vidurScope: VidurScope
    var notificationPreferences: [String: Bool]
    var signatureAsset: String?
    var backup: BackupSettings
    var integrations: IntegrationState
}
```


## `Manent/Models/Sharing.swift`

### ApprovalState

Value cases used by the domain declarations or feature logic. A declared case alone does not imply a working transition.

```swift
enum ApprovalState: String, Codable, Sendable {
    case pending, approved, requiresReview, withdrawn
}
```

### DeliveryState

Value cases used by the domain declarations or feature logic. A declared case alone does not imply a working transition.

```swift
enum DeliveryState: String, Codable, Sendable {
    case pending, sent, opened, failed
}
```

### DocumentFormat

Value cases used by the domain declarations or feature logic. A declared case alone does not imply a working transition.

```swift
enum DocumentFormat: String, Codable, Sendable {
    case minutesPDF, formalMoMPDF, text
}
```

### ApprovalRequest

Declared approver/requester and version link. No runtime approval creation or status updates.

```swift
struct ApprovalRequest: Entity {
    var id: UUID
    var versionID: UUID
    var approverID: UUID
    var requestedByID: UUID
    var state: ApprovalState
    var requestedAt: Date
    var respondedAt: Date?
    var feedback: String?
}
```

### SignatureRecord

Declared signer/version link. No signature capture or signing operation uses it.

```swift
struct SignatureRecord: Entity {
    var id: UUID
    var versionID: UUID
    var signerID: UUID
    var signerName: String
    var title: String
    var signedAt: Date
    var place: String?
    var signatureAsset: String?
}
```

### ShareBatch

Declared versioned delivery batch. DemoMinutesSharingView stores person IDs by meeting instead.

```swift
struct ShareBatch: Entity {
    var id: UUID
    var versionID: UUID
    var sentByID: UUID
    var format: DocumentFormat
    var createdAt: Date
    var sentAt: Date?
    var correctionOfBatchID: UUID?
}
```

### ShareRecipient

Declared recipient and delivery status. Runtime selection uses Person IDs.

```swift
struct ShareRecipient: Entity {
    var id: UUID
    var batchID: UUID
    var personID: UUID?
    var name: String
    var email: String
    var state: DeliveryState
    var sentAt: Date?
    var openedAt: Date?
    var failureMessage: String?
}
```

### CorrectionRecord

Declared version and share-batch links for corrections. No correction flow.

```swift
struct CorrectionRecord: Entity {
    var id: UUID
    var meetingID: UUID
    var previousVersionID: UUID
    var revisedVersionID: UUID
    var summary: String
    var shareBatchID: UUID?
}
```

## Runtime-only state

`DemoCaptureSession` is a temporary mutable struct in ManentStore.swift with optional meeting UUID, title, elapsed seconds, optional resume date, transcript visibility, bookmark offsets, note text/offset pairs, optional photo bytes, and optional RecordingIssue. beginDemoCapture creates it; capture controls and recovery mutate it; successful finish or discard clears it. `AppRoute` is a Hashable associated-value enum in `Navigation/AppRoute.swift`. The meeting, action and transcript UUIDs resolve in the destination; profile carries no ID. Feature-local enums such as the selected tab, actions filter and onboarding step are view state. See the source bundle for their exact cases.

## Mermaid ER diagram

Solid lines show exercised or stored relationships. Dashed lines show links declared in the types without a complete runtime workflow. Cardinality expresses the shape of the stored references. The code does not enforce database constraints.

```mermaid
erDiagram
UserAccount ||--o{ Workspace : owns
Workspace ||--o{ Person : scopes
Workspace ||--o{ Meeting : scopes
Workspace ||--o{ MeetingSeries : scopes
Workspace ||--o{ ActionItem : scopes
MeetingSeries o|--o{ Meeting : groups
Meeting o|--o{ Meeting : previousMeeting
Person o|--o{ Meeting : coordinates
Meeting ||--o{ MeetingParticipant : includes
Person ||--o{ MeetingParticipant : attends
Meeting ||--o{ Recording : has
Recording ||--o{ Bookmark : marks
Meeting ||--o{ MeetingNote : has
Recording o|--o{ MeetingNote : captures
Person o|--o{ MeetingNote : authors
Meeting ||--o{ ProcessingJob : processes
Recording o|--o{ ProcessingJob : inputFor
Meeting ||--o{ SpeakerTrack : includes
Recording ||--o{ SpeakerTrack : contains
MeetingParticipant o|--o{ SpeakerTrack : identifies
Person o|..o{ SpeakerTrack : suggests
Meeting ||--o{ TranscriptSegment : contains
Recording ||--o{ TranscriptSegment : contains
SpeakerTrack ||--o{ TranscriptSegment : speaks
Meeting ||--o{ EvidenceReference : contains
Recording ||--o{ EvidenceReference : anchors
EvidenceReference }o--o{ TranscriptSegment : references
Meeting ||--o{ MinutesDocument : documents
MinutesDocument ||--o{ MinutesVersion : owns
MinutesVersion ||--o| MinutesDocument : currentVersion
MinutesVersion o|..o{ MinutesVersion : parentVersion
MinutesVersion ||--o{ MinutesSection : contains
MinutesSection }o--o{ EvidenceReference : links
Meeting ||--o{ MeetingDecision : contains
Person o|..o{ MeetingDecision : decides
MeetingDecision }o..o{ EvidenceReference : links
Meeting o|--o{ ActionItem : tracks
MeetingDecision o|..o{ ActionItem : motivates
AgendaItem o|..o{ ActionItem : relates
Person o|--o{ ActionItem : ownsAction
Person ||--o{ ActionItem : assigns
Person o|--o{ ActionItem : completes
ActionItem }o..o{ EvidenceReference : links
Meeting }o--o{ Person : demoShareRecipients
Meeting o|--o{ SearchResult : meetingOrTranscript
ActionItem o|--o{ SearchResult : actionTarget
TranscriptSegment o|--o{ SearchResult : segmentTarget
EvidenceReference o|..o{ SearchResult : evidence
UserAccount ||..o{ UserProfile : profile
Person ||..o{ UserProfile : represents
Workspace ||..o| OrganizationProfile : organization
OrganizationProfile o|..o{ Workspace : organizationID
OrganizationProfile o|..o{ MinutesVersion : organizationSnapshot
MinutesTemplate o|..o{ OrganizationProfile : defaultTemplate
Workspace ||..o{ MinutesTemplate : defines
MinutesTemplate o|..o{ Meeting : configuredTemplate
MinutesTemplate ||..o{ TemplateSection : contains
MinutesTemplate o|..o{ MinutesVersion : templateSnapshot
Meeting ||..o{ AgendaItem : structuredAgenda
Recording ||..o{ RecordingSession : records
Meeting ||..o{ RecordingSession : session
RecordingSession ||..o{ RecordingEvent : events
Meeting ||..o{ Attachment : attachments
MeetingNote o|..o{ Attachment : note
Recording o|..o{ Attachment : recording
Workspace ||..o{ VoiceMemory : scopes
Person ||..o{ VoiceMemory : voice
MinutesVersion ||..o{ AttendanceSnapshot : attendance
Person ||..o{ AttendanceSnapshot : source
MinutesVersion ||..o{ ActionSnapshot : actions
ActionItem ||..o{ ActionSnapshot : source
MinutesVersion ||..o{ DecisionSnapshot : decisions
MeetingDecision ||..o{ DecisionSnapshot : source
DecisionSnapshot }o..o{ EvidenceReference : links
AgendaItem o|..o{ MeetingDecision : agenda
Meeting ||..o{ ActionSuggestion : proposes
Person o|..o{ ActionSuggestion : proposedOwner
AgendaItem o|..o{ ActionSuggestion : agenda
ActionItem o|..o{ ActionSuggestion : acceptedAction
ActionSuggestion }o..o{ EvidenceReference : links
ActionItem ||..o{ AssignmentResponse : assignment
ShareRecipient ||..o{ AssignmentResponse : responds
ShareBatch ||..o{ AssignmentResponse : delivery
MinutesVersion ||..o{ ApprovalRequest : approval
Person ||..o{ ApprovalRequest : approver
Person ||..o{ ApprovalRequest : requester
MinutesVersion ||..o{ SignatureRecord : signatures
SignatureRecord o|..o{ MinutesVersion : designatedSignature
Person ||..o{ SignatureRecord : signer
MinutesVersion ||..o{ ShareBatch : shares
Person ||..o{ ShareBatch : sender
ShareBatch o|..o{ ShareBatch : correctsBatch
ShareBatch ||..o{ ShareRecipient : recipients
Person o|..o{ ShareRecipient : contact
Meeting ||..o{ CorrectionRecord : corrections
MinutesVersion ||..o{ CorrectionRecord : previousVersion
MinutesVersion ||..o{ CorrectionRecord : revisedVersion
ShareBatch o|..o{ CorrectionRecord : batch
Workspace ||..o{ VidurConversation : scopes
Meeting o|..o{ VidurConversation : context
VidurConversation ||..o{ VidurMessage : messages
VidurMessage }o..o{ EvidenceReference : sources
VidurMessage }o..o{ Person : relatedPeople
VidurMessage }o..o{ ActionItem : relatedActions
Workspace ||..o{ AppNotification : scopes
Meeting o|..o{ AppNotification : meetingTarget
ActionItem o|..o{ AppNotification : actionTarget
ApprovalRequest o|..o{ AppNotification : approvalTarget
ShareBatch o|..o{ AppNotification : deliveryTarget
Workspace o|--o{ AppSettings : activeWorkspace
AppSettings ||--|| BackupSettings : embeds
AppSettings ||--|| IntegrationState : embeds
Meeting o|--o| DemoCaptureSession : liveContext
```

`recipientID` and notification delivery UUIDs are declared in unused models. Their conceptual mapping in the diagram is not resolved by active code. Optional fields are indicated in the exact declarations. Settings, recurrence and snapshot fields are embedded values rather than separate store tables.
