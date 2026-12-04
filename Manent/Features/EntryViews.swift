import SwiftUI

private let indigo = Color(red: 0.30, green: 0.25, blue: 0.88)

struct OnboardingView: View {
    @Environment(ManentStore.self) private var store
    @State private var page: Intro = .record

    private enum Intro: Int, CaseIterable {
        case record, minutes, vidur

        var title: String {
            switch self {
            case .record: "Record Every Meeting"
            case .minutes: "Minutes Write Themselves"
            case .vidur: "Ask Vidur Anything"
            }
        }

        var subtitle: String {
            switch self {
            case .record: "One tap captures the whole conversation, even without internet."
            case .minutes: "Decisions, actions and owners, ready the moment you stop."
            case .vidur: "Find what was said or decided."
            }
        }

        var assetPrefix: String { "Intro\(rawValue + 1)" }
    }

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Spacer()
                Button("Skip", action: store.completeOnboarding)
            }
            .padding(.horizontal)
            TabView(selection: $page) {
                ForEach(Intro.allCases, id: \.self) { item in
                    ScrollView {
                        VStack(spacing: 12) {
                            illustration(item)
                            Text(item.title).font(.title.bold())
                            Text(item.subtitle).foregroundStyle(.secondary)
                                .frame(maxWidth: 310)
                        }
                        .multilineTextAlignment(.center)
                        .padding()
                    }
                    .tag(item)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            HStack(spacing: 8) {
                ForEach(Intro.allCases, id: \.self) { item in
                    Capsule().fill(item == page ? indigo : Color.secondary.opacity(0.35))
                        .frame(width: item == page ? 20 : 8, height: 8)
                }
            }
            .accessibilityLabel("Page \(page.rawValue + 1) of 3")
            Button(page == .vidur ? "Get Started" : "Continue") {
                if let next = Intro(rawValue: page.rawValue + 1) {
                    page = next
                } else {
                    store.completeOnboarding()
                }
            }
            .buttonStyle(EntryButtonStyle(color: indigo, foreground: .white))
            .padding()
        }
        .tint(indigo)
        .background(LinearGradient(colors: [indigo.opacity(0.10), Color(.systemBackground)],
                                   startPoint: .top, endPoint: .bottom).ignoresSafeArea())
    }

    private func illustration(_ item: Intro) -> some View {
        ZStack {
            artwork(item.assetPrefix + "AmbientGlow", width: 290)
                .offset(x: -80, y: -75)
            artwork(item.assetPrefix + "AmbientGlow2", width: 260)
                .offset(x: 110, y: 90)
            artwork(item.assetPrefix + "Halo", width: 290)
            artwork(item.assetPrefix + "HaloRing", width: 350)
            switch item {
            case .record:
                Image(systemName: "waveform").font(.system(size: 82, weight: .bold))
                    .foregroundStyle(indigo)
                    .frame(width: 208, height: 145)
                    .background(.background, in: RoundedRectangle(cornerRadius: 32))
            case .minutes:
                Image(systemName: "list.bullet.rectangle.portrait").font(.system(size: 90))
                    .foregroundStyle(indigo)
                    .frame(width: 200, height: 167)
                    .background(.background, in: RoundedRectangle(cornerRadius: 28))
            case .vidur:
                VStack(alignment: .leading, spacing: 16) {
                    Text("Was the budget approved?").font(.headline)
                    Label("Vidur", systemImage: "sparkles").foregroundStyle(indigo)
                    Text("It’s waiting for the Finance estimate.").foregroundStyle(.secondary)
                }
                .padding(20)
                .background(.background, in: RoundedRectangle(cornerRadius: 24))
            }
            if item != .vidur {
                artwork(item.assetPrefix + "Badge", width: 62).offset(x: 95, y: 72)
            }
        }
        .frame(height: 380)
        .frame(maxWidth: .infinity)
        .clipped()
        .accessibilityHidden(true)
    }
}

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

private struct EmailEntryView: View {
    @Environment(ManentStore.self) private var store
    @State private var email = ""
    @State private var requestedEmail: String?
    @FocusState private var focused: Bool

    private var address: String { email.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        EmailLayout(title: "Continue with Email", subtitle: "We’ll email you a 6-digit code.") {
            TextField("Email address", text: $email)
                .keyboardType(.emailAddress).textContentType(.emailAddress)
                .textInputAutocapitalization(.never).autocorrectionDisabled()
                .focused($focused)
                .submitLabel(.go)
                .onSubmit(sendCode)
                .modifier(EntryField())
        } controls: {
            Button("Send Code", action: sendCode)
                .buttonStyle(EntryButtonStyle(color: indigo, foreground: .white))
                // The Send Code frame has a small leading/trailing inset difference.
                .padding(.leading, 4).padding(.trailing, 12)
                .disabled(!ManentStore.validDemoEmail(address))
        }
        .navigationDestination(item: $requestedEmail) { VerifyEmailView(email: $0) }
        .onAppear { focused = true }
    }

    private func sendCode() {
        guard store.requestDemoCode(email: address) else { return }
        requestedEmail = address
    }
}

private struct VerifyEmailView: View {
    @Environment(ManentStore.self) private var store
    let email: String
    @State private var code = ""
    @State private var status: String?
    @FocusState private var focused: Bool

    var body: some View {
        EmailLayout(title: "Verify Your Email", subtitle: "Enter the 6-digit code we sent to\n\(email).") {
            TextField("6-digit code", text: $code, prompt: Text(""))
                .keyboardType(.numberPad).textContentType(.oneTimeCode)
                .focused($focused)
                .onChange(of: code) { _, value in
                    code = String(value.filter { "0123456789".contains($0) }.prefix(6))
                    status = nil
                }
                .modifier(EntryField())
        } controls: {
            Button("Verify and Continue") {
                if !store.verifyDemoCode(email: email, code: code) {
                    status = "Incorrect verification code."
                }
            }
            .buttonStyle(EntryButtonStyle(color: indigo, foreground: .white))
            .disabled(code.count != 6)
            .padding(.leading, 4).padding(.trailing, 12)
            Button("Resend Code") {
                guard store.requestDemoCode(email: email) else { return }
                code = ""
                status = "Demo code resent."
                focused = true
            }
            .frame(minHeight: 50)
            if let status {
                Text(status).font(.footnote).foregroundStyle(.secondary)
            }
        }
        .onAppear { focused = true }
    }
}

private struct EmailLayout<Field: View, Controls: View>: View {
    let title: String
    let subtitle: String
    @ViewBuilder let field: () -> Field
    @ViewBuilder let controls: () -> Controls

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                artwork("EmailSfSymbolEnvelope", width: 60).accessibilityHidden(true)
                Text(title).font(.largeTitle.bold())
                    .accessibilityAddTraits(.isHeader)
                    .padding(.top, 12)
                Text(subtitle)
                    .font(.subheadline).foregroundStyle(.secondary)
                    .frame(minHeight: 40, alignment: .top)
                    .padding(.top, 8)
                field()
                    .padding(.top, 22)
                VStack(spacing: 14, content: controls)
                    .padding(.top, 22)
            }
            .multilineTextAlignment(.center)
            .padding(.horizontal, 16)
            .padding(.top, 4)
            .padding(.bottom, 16)
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(Color(.systemGroupedBackground))
        .navigationBarTitleDisplayMode(.inline)
        .toolbarRole(.editor)
        .tint(indigo)
    }
}

private struct EntryField: ViewModifier {
    func body(content: Content) -> some View {
        content.font(.body)
            .multilineTextAlignment(.leading)
            .padding(.horizontal, 16)
            .frame(minHeight: 52)
            .background(Color(.secondarySystemGroupedBackground), in: Capsule())
    }
}

struct EntryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled
    let color: Color
    let foreground: Color

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .frame(maxWidth: .infinity, minHeight: 50)
            .foregroundStyle(isEnabled ? foreground : Color(.tertiaryLabel))
            .background(isEnabled ? color : Color(.quaternarySystemFill), in: Capsule())
            .opacity(configuration.isPressed ? 0.78 : 1)
    }
}

private func artwork(_ name: String, width: CGFloat) -> some View {
    Image(name).resizable().scaledToFit().frame(width: width)
}
