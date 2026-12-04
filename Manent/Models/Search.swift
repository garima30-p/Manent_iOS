import Foundation

enum SearchScope: String, Codable, Sendable, CaseIterable {
    case all, meetings, transcripts, actions
}

enum VidurScope: String, Codable, Sendable {
    case allMeetings, thisMeeting, thisMeetingAndSeries
}

enum MessageRole: String, Codable, Sendable {
    case user, assistant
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
