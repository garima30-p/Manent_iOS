import SwiftUI

extension View {
    func appDestinations() -> some View {
        navigationDestination(for: AppRoute.self) { route in
            switch route {
            case .meeting(let id): MeetingDetailView(id: id)
            case .action(let id): ActionDetailView(id: id)
            case .transcript(let meeting, let segment): TranscriptDetailView(meetingID: meeting, segmentID: segment)
            case .profile: ProfileView()
            }
        }
    }
}
