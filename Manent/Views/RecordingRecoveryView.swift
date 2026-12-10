import SwiftUI

struct RecordingRecoveryView: View {
    let issue: RecordingIssue
    let title: String
    let resume: (Bool) -> Void
    let finish: () -> Void
    let keepVoiceNote: () -> Void
    let delete: () -> Void
    let checkMic: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.46).ignoresSafeArea()
            VStack(alignment: .leading, spacing: 8) {
                Text(copy.heading).font(.headline).foregroundStyle(.primary)
                Text(copy.message).font(.subheadline).foregroundStyle(.secondary)
                VStack(spacing: 6) {
                    buttons
                }
                .padding(.top, 12)
            }
            .padding(20)
            .frame(maxWidth: 300)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 34))
            .environment(\.colorScheme, .light)
            .accessibilityAddTraits(.isModal)
        }
    }

    private var copy: (heading: String, message: String) {
        switch issue {
        case .phoneCall:
            ("Paused for your call", "Recording resumes when you come back. Nothing said during the call is recorded.")
        case .microphoneChanged:
            ("AirPods disconnected", "Now using the iPhone microphone. Keep iPhone near the people speaking.")
        case .noSound:
            ("We can’t hear anything", "No sound for 30 seconds. Check the microphone or move closer.")
        case .lowBattery:
            ("Battery at 10%", "Recording continues and is saved every minute, so nothing is lost if iPhone turns off. Plug in to be safe.")
        case .lowStorage:
            ("iPhone Storage Almost Full", "About 12 minutes of recording space left. Finish now, or keep going and Manent stops safely when space runs out.")
        case .veryShort:
            ("Only 40 Seconds Recorded", "Short recordings rarely make useful minutes. Keep it as a voice note, or delete it.")
        case .recoveredAfterClose:
            ("Recording Saved", "Manent closed while recording \(title). The first 32 minutes are safe on this iPhone.")
        case .unavailable:
            ("Microphone unavailable", "Check the microphone and try again.")
        }
    }

    @ViewBuilder
    private var buttons: some View {
        switch issue {
        case .phoneCall:
            choice("Resume", primary: true) { resume(true) }
        case .microphoneChanged:
            choice("OK", primary: true) { resume(false) }
        case .noSound, .unavailable:
            choice("Check Mic", primary: true, action: checkMic)
        case .lowBattery:
            choice("Keep Recording", primary: true) { resume(false) }
            choice("Finish Now", action: finish)
        case .lowStorage:
            choice("Finish Recording", primary: true, action: finish)
            choice("Keep Recording") { resume(false) }
        case .veryShort:
            choice("Keep as Voice Note", primary: true, action: keepVoiceNote)
            choice("Delete Recording", destructive: true, action: delete)
            choice("Keep Recording") { resume(true) }
        case .recoveredAfterClose:
            choice("Write Minutes", primary: true, action: finish)
            choice("Continue Recording") { resume(true) }
            choice("Delete Recording", destructive: true, action: delete)
        }
    }

    private func choice(_ title: String, primary: Bool = false, destructive: Bool = false,
                        action: @escaping () -> Void) -> some View {
        Button(title, role: destructive ? .destructive : nil, action: action)
            .fontWeight(.semibold)
            .buttonStyle(EntryButtonStyle(
                color: primary ? Color(red: 0.30, green: 0.25, blue: 0.89) : Color(.systemGray5),
                foreground: primary ? .white : destructive ? .red : .primary
            ))
    }
}

#Preview {
    RecordingRecoveryView(
        issue: .phoneCall,
        title: "Design review",
        resume: { _ in },
        finish: {},
        keepVoiceNote: {},
        delete: {},
        checkMic: {}
    )
}
