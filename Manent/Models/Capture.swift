import Foundation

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
