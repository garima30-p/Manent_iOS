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
