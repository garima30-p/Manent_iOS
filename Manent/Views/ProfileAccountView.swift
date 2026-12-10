import PhotosUI
import SwiftUI

struct ProfileAccountView: View {
    @Environment(ManentStore.self) private var store
    @State private var confirmSignOut = false

    var body: some View {
        List {
            Section {
                VStack(spacing: 8) {
                    Image("TabsAvatarDefaultIOsPerson")
                        .resizable().scaledToFit()
                        .frame(width: 96, height: 96)
                        .accessibilityHidden(true)
                    Text(store.person(store.currentPersonID)?.profileDisplayName ?? store.workspace.name)
                        .font(.title2.bold())
                    Text(store.account?.email ?? "Guest").font(.subheadline).foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .listRowBackground(Color.clear)
            }
            Section {
                Button("Sign Out", role: .destructive) { confirmSignOut = true }
            }
        }
        .navigationTitle("Account")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Sign Out?", isPresented: $confirmSignOut) {
            Button("Cancel", role: .cancel) { confirmSignOut = false }
            Button("Sign Out", role: .destructive) { store.signOut() }
        } message: {
            Text("Signing out resets this demo session.")
        }
    }
}

#Preview {
    let store = ManentStore()
    store.enterDemo(provider: .email, email: "demo@example.com")
    return NavigationStack {
        ProfileAccountView()
    }
    .environment(store)
}
