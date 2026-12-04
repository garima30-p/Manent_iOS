import Foundation

protocol Entity: Identifiable, Codable, Sendable where ID == UUID {}

enum AccountProvider: String, Codable, Sendable {
    case guest, apple, email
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
    var phone: String?
    var prefix: String?
    var designation: String?
    var directorID: String?
}
