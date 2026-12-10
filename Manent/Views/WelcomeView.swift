import SwiftUI

struct WelcomeView: View {
    @Environment(ManentStore.self) private var store
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        NavigationStack {
            GeometryReader { geometry in
                ScrollView {
                    VStack(spacing: 0) {
                        logo
                            .padding(.top, max(36, 186 - geometry.safeAreaInsets.top))
                        Text("Manent")
                            .font(.system(size: 44, weight: .bold, design: .rounded))
                            .tracking(-0.66)
                            .foregroundStyle(colorScheme == .light ? Color(red: 0.118, green: 0.106, blue: 0.294) : .primary)
                            .padding(.top, 36)
                        Text("Words fly. Manent stays.")
                            .font(.title3)
                            .foregroundStyle(.secondary)
                            .padding(.top, 8)
                        Spacer(minLength: 30)
                        Text("Your recordings stay on this iPhone.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .padding(.bottom, 18)
                        Button {
                            store.enterDemo(provider: .apple)
                        } label: {
                            Label("Continue with Apple", systemImage: "apple.logo")
                        }
                        .buttonStyle(EntryButtonStyle(color: .black, foreground: .white))
                        NavigationLink("Continue with Email") { EmailEntryView() }
                            .buttonStyle(EntryButtonStyle(color: Color(.secondarySystemFill), foreground: indigo))
                            .padding(.top, 8)
                        Button("Not Now") { store.enterDemo(provider: .guest) }
                            .frame(minHeight: 50)
                            .padding(.top, 14)
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 32)
                    .frame(width: geometry.size.width)
                    .frame(minHeight: geometry.size.height)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
            .background {
                LinearGradient(stops: [
                    .init(color: colorScheme == .light ? Color(red: 0.933, green: 0.933, blue: 1) : Color(.systemGroupedBackground), location: 0),
                    .init(color: colorScheme == .light ? Color(red: 0.969, green: 0.969, blue: 0.988) : Color(.systemBackground), location: 0.55),
                    .init(color: Color(.systemBackground), location: 1)
                ], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
            }
            .tint(indigo)
        }
    }

    private var logo: some View {
        RoundedRectangle(cornerRadius: 29)
            .fill(LinearGradient(
                colors: [Color(red: 0.427, green: 0.388, blue: 1), Color(red: 0.227, green: 0.184, blue: 0.788)],
                startPoint: .topLeading, endPoint: .bottomTrailing
            ))
            .frame(width: 128, height: 128)
            .overlay { artwork("WelcomeLogoMarkManent", width: 93.75).offset(x: -1.25, y: 1.25) }
            .shadow(color: indigo.opacity(0.35), radius: 16, y: 16)
            .background {
                // Decoration uses the icon as its anchor and does not set the column width.
                ZStack {
                    artwork("WelcomeAmbientGlow", width: 480).blur(radius: 44).offset(x: 9, y: 20)
                    artwork("WelcomeAmbientGlow2", width: 440).blur(radius: 48).offset(x: 153, y: 132)
                    artwork("WelcomeGlow", width: 340).blur(radius: 26)
                    artwork("WelcomeHaloRing", width: 420)
                    artwork("WelcomeHaloRing1", width: 300)
                }
                .allowsHitTesting(false)
            }
            .accessibilityHidden(true)
    }
}

#Preview {
    WelcomeView()
        .environment(ManentStore())
}
