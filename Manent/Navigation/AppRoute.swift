import Foundation

enum AppRoute: Hashable {
    case meeting(UUID)
    case action(UUID)
    case transcript(UUID, UUID)
    case profile
}
