import SwiftUI

@main
struct ManentApp: App {
    @State private var store = ManentStore()

    var body: some Scene {
        WindowGroup {
            AppRootView()
                .environment(store)
                .environment(\.timeZone, store.calendar.timeZone)
        }
    }
}

struct AppRootView: View {
    @Environment(ManentStore.self) private var store

    var body: some View {
        if store.account != nil {
            MainTabs()
        } else if store.settings.onboardingCompleted {
            WelcomeView()
        } else {
            OnboardingView()
        }
    }
}

enum AppRoute: Hashable {
    case meeting(UUID)
    case action(UUID)
    case transcript(UUID, UUID)
    case profile
}

struct MainTabs: View {
    private enum MainTab: Hashable { case meetings, actions, search }
    @State private var selection = MainTab.meetings
    @State private var meetingsPath: [AppRoute] = []
    @State private var actionsPath: [AppRoute] = []
    @State private var searchPath: [AppRoute] = []

    var body: some View {
        TabView(selection: $selection) {
            Tab("Meetings", systemImage: "calendar", value: MainTab.meetings) {
                NavigationStack(path: $meetingsPath) {
                    MeetingsView(openSearch: { selection = .search }).appDestinations()
                }
            }
            Tab("Actions", systemImage: "checklist", value: MainTab.actions) {
                NavigationStack(path: $actionsPath) {
                    ActionsView().appDestinations()
                }
            }
            Tab(value: MainTab.search, role: .search) {
                NavigationStack(path: $searchPath) {
                    SearchView().appDestinations()
                }
            }
        }
    }
}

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
