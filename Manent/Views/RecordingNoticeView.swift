import AVFoundation
import SwiftUI

struct RecordingNoticeView: View {
    @Environment(ManentStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let onStart: () -> Void
    @State private var playNotice = true
    @State private var skipNextTime = false
    @State private var startRequested = false

    private static let speaker = AVSpeechSynthesizer()
    private static let notice = "This meeting is being recorded and transcribed on this iPhone."

    var body: some View {
        ScrollView {
            VStack(spacing: 8) {
                Image(systemName: "mic.fill").font(.largeTitle).foregroundStyle(.indigo)
                Text("Let Everyone Know").font(.title2.bold())
                Text("People should know they’re being recorded. Manent can say it for you, or you can tell them yourself.")
                    .font(.subheadline).foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 14)
                VStack(spacing: 0) {
                    choice("Play a Short Notice", detail: "“" + Self.notice + "”", play: true)
                    choice("I’ve Told Everyone", detail: "Nothing is played.", play: false)
                    Toggle("Don’t Ask Again", isOn: $skipNextTime).padding(16)
                }
                .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 26))
                Button("Start Recording") {
                    guard !startRequested else { return }
                    startRequested = true
                    store.rememberRecordingNoticePreference(skipNextTime)
                    if playNotice { Self.speaker.speak(AVSpeechUtterance(string: Self.notice)) }
                    dismiss()
                    onStart()
                }
                .buttonStyle(EntryButtonStyle(color: .indigo, foreground: .white))
                .padding(.horizontal, 7)
                .padding(.top, 14)
            }
            .padding(16)
            .padding(.top, 24)
        }
        .background(Color(.systemGroupedBackground))
        .overlay(alignment: .topLeading) {
            Button("Close", systemImage: "xmark") { dismiss() }
                .labelStyle(.iconOnly).buttonStyle(.glass).buttonBorderShape(.circle)
                .padding(.leading, 16).padding(.top, 16)
        }
        .presentationDetents([.height(500), .large])
        .presentationDragIndicator(.visible)
    }

    private func choice(_ title: String, detail: String, play: Bool) -> some View {
        Button {
            playNotice = play
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title).foregroundStyle(.primary)
                    Text(detail).font(.footnote).foregroundStyle(.secondary)
                }
                Spacer()
                if playNotice == play {
                    Image(systemName: "checkmark").foregroundStyle(.indigo)
                }
            }
            .padding(.horizontal, 16).padding(.vertical, 12)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(playNotice == play ? .isSelected : [])
    }
}

#Preview {
    RecordingNoticeView(onStart: {})
        .environment(ManentStore())
}
