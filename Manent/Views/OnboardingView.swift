import SwiftUI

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

#Preview {
    OnboardingView()
        .environment(ManentStore())
}
