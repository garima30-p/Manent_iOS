import SwiftUI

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

#Preview {
    AppRootView()
        .environment(ManentStore())
}
