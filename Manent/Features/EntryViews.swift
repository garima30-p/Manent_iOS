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

    var body: some View {
        NavigationStack {
            GeometryReader { geometry in
                ScrollView {
                    VStack(spacing: 8) {
                        ZStack {
                            artwork("WelcomeAmbientGlow", width: 330).offset(x: -40, y: -48)
                            artwork("WelcomeAmbientGlow2", width: 280).offset(x: 130, y: 60)
                            artwork("WelcomeGlow", width: 310)
                            artwork("WelcomeHaloRing", width: 300)
                            artwork("WelcomeHaloRing1", width: 420)
                            artwork("WelcomeLogoMarkManent", width: 86)
                                .frame(width: 128, height: 128)
                                .background(indigo.gradient, in: RoundedRectangle(cornerRadius: 30))
                        }
                        .accessibilityHidden(true)
                        .frame(height: 218)
                        Text("Manent").font(.system(.largeTitle, design: .rounded, weight: .bold))
                        Text("Words fly. Manent stays.").font(.title3).foregroundStyle(.secondary)
                        Spacer(minLength: 48)
                        Text("Your recordings stay on this iPhone.")
                            .font(.footnote).foregroundStyle(.secondary)
                            .padding(.bottom, 10)
                        Button {
                            store.enterDemo(provider: .apple)
                        } label: {
                            Label("Continue with Apple", systemImage: "apple.logo")
                        }
                        .buttonStyle(EntryButtonStyle(color: .black, foreground: .white))
                        NavigationLink("Continue with Email") { EmailEntryView() }
                            .buttonStyle(EntryButtonStyle(color: Color(.secondarySystemFill), foreground: indigo))
                        Button("Not Now") { store.enterDemo(provider: .guest) }
                            .padding(.vertical, 18)
                    }
                    .padding(.horizontal)
                    .padding(.top, 80)
                    .padding(.bottom, 24)
                    .frame(minHeight: geometry.size.height)
                }
                .clipped()
            }
            .background(LinearGradient(colors: [indigo.opacity(0.10), Color(.systemBackground)],
                                       startPoint: .top, endPoint: .bottom).ignoresSafeArea())
            .tint(indigo)
        }
    }
}

private struct EmailEntryView: View {
    @State private var email = ""

    private var address: String { email.trimmingCharacters(in: .whitespacesAndNewlines) }
    private var valid: Bool {
        let parts = address.split(separator: "@", omittingEmptySubsequences: false)
        return parts.count == 2 && !parts[0].isEmpty && parts[1].contains(".")
            && !address.contains(where: \.isWhitespace)
    }

    var body: some View {
        Form {
            Section {
                TextField("Email address", text: $email)
                    .keyboardType(.emailAddress).textContentType(.emailAddress)
                    .textInputAutocapitalization(.never).autocorrectionDisabled()
                NavigationLink("Continue") { VerifyEmailView(email: address) }
                    .disabled(!valid)
            } header: {
                artwork("EmailSfSymbolEnvelope", width: 38).accessibilityHidden(true)
            } footer: {
                Text("Demo sign-in uses a local verification code.")
            }
        }
        .navigationTitle("Continue with Email")
    }
}

private struct VerifyEmailView: View {
    @Environment(ManentStore.self) private var store
    let email: String
    @State private var code = ""
    @State private var invalid = false

    var body: some View {
        Form {
            Section {
                TextField("6-digit code", text: $code)
                    .keyboardType(.numberPad).textContentType(.oneTimeCode)
                    .onChange(of: code) { _, value in
                        code = String(value.filter { "0123456789".contains($0) }.prefix(6))
                        invalid = false
                    }
                Button("Verify") {
                    if code == "123456" {
                        store.enterDemo(provider: .email, email: email)
                    } else {
                        invalid = true
                    }
                }
                .disabled(code.count != 6)
                Button("Resend demo code") { code = ""; invalid = false }
            } header: {
                Text(email)
            } footer: {
                Text(invalid ? "Incorrect code. Use 123456 for the demo." : "Demo code: 123456")
            }
        }
        .navigationTitle("Verify Your Email")
    }
}

private struct EntryButtonStyle: ButtonStyle {
    let color: Color
    let foreground: Color

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .frame(maxWidth: .infinity, minHeight: 50)
            .foregroundStyle(foreground)
            .background(color, in: Capsule())
            .opacity(configuration.isPressed ? 0.78 : 1)
    }
}

private func artwork(_ name: String, width: CGFloat) -> some View {
    Image(name).resizable().scaledToFit().frame(width: width)
}
