import Foundation

enum ActionStatus: String, Codable, Sendable {
    case open, done
}

enum AssignmentState: String, Codable, Sendable {
    case pending, confirmed, correctionRequested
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
    func isOverdue(at now: Date, calendar: Calendar = .current) -> Bool {
        guard status == .open, let dueAt else { return false }
        return calendar.startOfDay(for: dueAt) < calendar.startOfDay(for: now)
    }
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
