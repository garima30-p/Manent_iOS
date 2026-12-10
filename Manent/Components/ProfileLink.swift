import SwiftUI

struct ProfileLink: View {
    var body: some View {
        NavigationLink(value: AppRoute.profile) {
            Image("TabsAvatarDefaultIOsPerson").resizable().scaledToFit().frame(width: 32, height: 32)
        }
        .accessibilityLabel("Profile and Settings")
    }
}

#Preview {
    NavigationStack {
        Text("Meetings")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    ProfileLink()
                }
            }
            .appDestinations()
    }
    .environment(ManentStore())
}
