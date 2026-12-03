import Foundation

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
