import Foundation

enum PermissionState: String, Codable, Sendable {
    case unknown, granted, denied, restricted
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
