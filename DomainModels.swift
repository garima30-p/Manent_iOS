import Foundation

// Proposed domain contract for Manent v5. No SwiftUI or persistence dependency.
typealias ID = UUID
protocol Entity: Identifiable, Codable, Sendable where ID == UUID {}
enum AccountProvider: String, Codable, Sendable {
    case guest, apple, email
}

enum Attendance: String, Codable, Sendable {
    case expected, present, absent, onLeave
}

enum ParticipantRole: String, Codable, Sendable {
    case chairperson, coordinator, member, invitee, secretary, guest
}

enum RepeatFrequency: String, Codable, Sendable {
    case none, daily, weekly, monthly, yearly, custom
}

enum MeetingState: String, Codable, Sendable {
    case scheduled, recording, processing, needsSpeakerReview, recordReady, cancelled
}

enum CaptureSource: String, Codable, Sendable {
    case microphone, importedAudio, notesOnly
}

enum CaptureState: String, Codable, Sendable {
    case preparing, recording, paused, interrupted, finishing, saved, failed
}

enum RecordingIssue: String, Codable, Sendable {
    case phoneCall, microphoneChanged, noSound, lowBattery, lowStorage, veryShort, recoveredAfterClose, unavailable
}

enum JobState: String, Codable, Sendable {
    case queued, running, succeeded, failed, cancelled
}

enum JobStage: String, Codable, Sendable {
    case transcription, speakerIdentification, minutesGeneration
}

enum ReviewState: String, Codable, Sendable {
    case suggested, accepted, dismissed
}

enum DecisionStatus: String, Codable, Sendable {
    case agreed, deferred, rejected, proposed
}

enum ActionStatus: String, Codable, Sendable {
    case open, done
}

enum AssignmentState: String, Codable, Sendable {
    case pending, confirmed, correctionRequested
}

enum VersionState: String, Codable, Sendable {
    case draft, reviewed, signed
}

enum ApprovalState: String, Codable, Sendable {
    case pending, approved, requiresReview, withdrawn
}

enum DeliveryState: String, Codable, Sendable {
    case pending, sent, opened, failed
}

enum DocumentFormat: String, Codable, Sendable {
    case minutesPDF, formalMoMPDF, text
}

enum PermissionState: String, Codable, Sendable {
    case unknown, granted, denied, restricted
}

enum SearchScope: String, Codable, Sendable {
    case all, meetings, transcripts, actions
}

enum VidurScope: String, Codable, Sendable {
    case allMeetings, thisMeeting, thisMeetingAndSeries
}

enum MessageRole: String, Codable, Sendable {
    case user, assistant
}

enum TemplateKind: String, Codable, Sendable {
    case corporateIndia, boardSS1, generalSS2, projectReview
}

enum WorkspaceKind: String, Codable, Sendable {
    case personal, organization
}

struct UserAccount: Entity {
    var id: UUID
    var provider: AccountProvider
    var email: String?
    var deletionRequestedAt: Date?
}

struct UserProfile: Entity {
    var id: UUID
    var accountID: UUID
    var personID: UUID
    var name: String
    var title: String
    var avatarAsset: String?
}

struct Workspace: Entity {
    var id: UUID
    var name: String
    var kind: WorkspaceKind
    var organizationID: UUID?
    var ownerAccountID: UUID
}

struct OrganizationProfile: Entity {
    var id: UUID
    var workspaceID: UUID
    var name: String
    var address: String?
    var logoAsset: String?
    var letterheadText: String?
    var defaultTemplateID: UUID?
}

struct Person: Entity {
    var id: UUID
    var workspaceID: UUID
    var name: String
    var email: String?
    var title: String?
    var avatarAsset: String?
    var colorToken: String?
    var contactIdentifier: String?
}

struct RecurrenceRule: Codable, Sendable {
    var frequency: RepeatFrequency
    var interval: Int
    var weekdays: [Int]
    var endsAt: Date?
    var timeZoneID: String
}

struct MeetingSeries: Entity {
    var id: UUID
    var workspaceID: UUID
    var title: String
    var colorToken: String
    var recurrence: RecurrenceRule?
    var archived: Bool
}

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

struct MeetingParticipant: Entity {
    var id: UUID
    var meetingID: UUID
    var personID: UUID
    var role: ParticipantRole
    var attendance: Attendance
}

struct AgendaItem: Entity {
    var id: UUID
    var meetingID: UUID
    var title: String
    var notes: String?
    var order: Int
}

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

struct RecordingEvent: Entity {
    var id: UUID
    var sessionID: UUID
    var issue: RecordingIssue
    var occurredAt: Date
    var offsetSeconds: Double
    var resolvedAt: Date?
}

struct Bookmark: Entity {
    var id: UUID
    var recordingID: UUID
    var offsetSeconds: Double
    var label: String?
}

struct MeetingNote: Entity {
    var id: UUID
    var meetingID: UUID
    var recordingID: UUID?
    var offsetSeconds: Double?
    var authorID: UUID?
    var text: String
    var createdAt: Date
}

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

struct VoiceMemory: Entity {
    var id: UUID
    var workspaceID: UUID
    var personID: UUID
    var localReference: String
    var consentedAt: Date
    var lastUsedAt: Date?
}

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

struct EvidenceReference: Entity {
    var id: UUID
    var meetingID: UUID
    var recordingID: UUID
    var segmentIDs: [UUID]
    var startSeconds: Double
    var endSeconds: Double
    var excerpt: String
}

struct MinutesSection: Entity {
    var id: UUID
    var key: String
    var title: String
    var body: String
    var order: Int
    var evidenceIDs: [UUID]
}

struct TemplateSection: Entity {
    var id: UUID
    var key: String
    var title: String
    var order: Int
    var enabled: Bool
    var wording: String?
}

struct MinutesTemplate: Entity {
    var id: UUID
    var workspaceID: UUID
    var kind: TemplateKind
    var name: String
    var sections: [TemplateSection]
}

struct MinutesDocument: Entity {
    var id: UUID
    var meetingID: UUID
    var currentVersionID: UUID
    var documentNumber: String?
}

struct AttendanceSnapshot: Codable, Sendable {
    var personID: UUID
    var name: String
    var role: ParticipantRole
    var attendance: Attendance
}

struct DecisionSnapshot: Codable, Sendable {
    var decisionID: UUID
    var text: String
    var status: DecisionStatus
    var rationale: String?
    var evidenceIDs: [UUID]
}

struct ActionSnapshot: Codable, Sendable {
    var actionID: UUID
    var title: String
    var ownerName: String?
    var dueAt: Date?
    var status: ActionStatus
}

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
    func isOverdue(at now: Date, calendar: Calendar = .current) -> Bool { guard status == .open, let dueAt else { return false }
    return calendar.startOfDay(for: dueAt) < calendar.startOfDay(for: now) }
}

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

struct AssignmentResponse: Entity {
    var id: UUID
    var actionID: UUID
    var recipientID: UUID
    var shareBatchID: UUID
    var state: AssignmentState
    var message: String?
    var respondedAt: Date?
}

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

struct ShareBatch: Entity {
    var id: UUID
    var versionID: UUID
    var sentByID: UUID
    var format: DocumentFormat
    var createdAt: Date
    var sentAt: Date?
    var correctionOfBatchID: UUID?
}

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

struct CorrectionRecord: Entity {
    var id: UUID
    var meetingID: UUID
    var previousVersionID: UUID
    var revisedVersionID: UUID
    var summary: String
    var shareBatchID: UUID?
}

struct VidurConversation: Entity {
    var id: UUID
    var workspaceID: UUID
    var scope: VidurScope
    var meetingID: UUID?
    var createdAt: Date
}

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

enum SearchTarget: Codable, Sendable {
    case meeting(UUID), transcript(meetingID: UUID, segmentID: UUID), action(UUID)
}

struct SearchResult: Entity {
    var id: UUID
    var target: SearchTarget
    var title: String
    var excerpt: String?
    var evidenceID: UUID?
}

enum NotificationTarget: Codable, Sendable {
    case meeting(UUID), action(UUID), approval(UUID), delivery(UUID)
}

struct AppNotification: Entity {
    var id: UUID
    var workspaceID: UUID
    var title: String
    var body: String
    var target: NotificationTarget
    var createdAt: Date
    var readAt: Date?
}

struct BackupSettings: Codable, Sendable {
    var enabled: Bool
    var includeAudio: Bool
    var wifiOnly: Bool
    var lastBackupAt: Date?
    var lastBackupBytes: Int64?
}

struct IntegrationState: Codable, Sendable {
    var microphone: PermissionState
    var calendar: PermissionState
    var contacts: PermissionState
    var notifications: PermissionState
    var calendarEnabled: Bool
    var contactsEnabled: Bool
}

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


// Service contracts. Mock implementations should be injected from the app composition root.
struct MeetingDraft: Codable, Sendable {
    var meeting: Meeting
    var agenda: [AgendaItem]
    var participants: [MeetingParticipant]
}

protocol MeetingRepository: Sendable {
    func meetings(workspaceID: UUID) async throws -> [Meeting]
    func save(_ draft: MeetingDraft) async throws
    func delete(meetingID: UUID) async throws
}

protocol ActionRepository: Sendable {
    func actions(workspaceID: UUID) async throws -> [ActionItem]
    func save(_ action: ActionItem) async throws
    func acceptSuggestion(id: UUID) async throws -> ActionItem
}

protocol CaptureService: Sendable {
    func start(meetingID: UUID) async throws -> RecordingSession
    func pause(sessionID: UUID) async throws
    func resume(sessionID: UUID) async throws
    func bookmark(sessionID: UUID) async throws -> Bookmark
    func finish(sessionID: UUID) async throws -> Recording
}

protocol ProcessingService: Sendable {
    func process(recordingID: UUID) async throws -> ProcessingJob
    func retry(jobID: UUID) async throws -> ProcessingJob
}

protocol VidurService: Sendable {
    func answer(question: String, scope: VidurScope, meetingID: UUID?, workspaceID: UUID) async throws -> VidurMessage
}

protocol SearchService: Sendable {
    func search(query: String, scope: SearchScope, workspaceID: UUID) async throws -> [SearchResult]
}

protocol SharingService: Sendable {
    func send(batch: ShareBatch, recipients: [ShareRecipient]) async throws -> [ShareRecipient]
}

protocol AuthenticationService: Sendable {
    func guest() async throws -> UserAccount
    func apple() async throws -> UserAccount
    func requestCode(email: String) async throws
    func verify(email: String, code: String) async throws -> UserAccount
    func signOut() async throws
}

