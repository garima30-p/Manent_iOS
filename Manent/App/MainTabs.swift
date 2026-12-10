import SwiftUI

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

#Preview {
    let store = ManentStore()
    store.enterDemo(provider: .guest)
    return MainTabs()
        .environment(store)
}
