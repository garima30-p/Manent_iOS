import Foundation

enum ApprovalState: String, Codable, Sendable {
    case pending, approved, requiresReview, withdrawn
}

enum DeliveryState: String, Codable, Sendable {
    case pending, sent, opened, failed
}

enum DocumentFormat: String, Codable, Sendable {
    case minutesPDF, formalMoMPDF, text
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
