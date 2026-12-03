import Foundation

enum DecisionStatus: String, Codable, Sendable {
    case agreed, deferred, rejected, proposed
}

enum ReviewState: String, Codable, Sendable {
    case suggested, accepted, dismissed
}

enum TemplateKind: String, Codable, Sendable {
    case corporateIndia, boardSS1, generalSS2, projectReview
}

enum VersionState: String, Codable, Sendable {
    case draft, reviewed, signed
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
