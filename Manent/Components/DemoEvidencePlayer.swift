import AVFoundation
import SwiftUI

struct DemoEvidencePlayer: View {
    @Environment(\.dismiss) private var dismiss
    let evidence: EvidenceReference
    let title: String
    @State private var player = AVSpeechSynthesizer()

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 16) {
                Text(title).font(.headline)
                Text(evidence.excerpt)
                Button("Play sample", systemImage: "play.fill") {
                    player.stopSpeaking(at: .immediate)
                    player.speak(AVSpeechUtterance(string: evidence.excerpt))
                }
                .buttonStyle(.borderedProminent).tint(.indigo)
            }
            .padding(24)
            .navigationTitle("Recording")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Close", systemImage: "xmark") { dismiss() } } }
        }
        .presentationDetents([.medium])
        .onDisappear { player.stopSpeaking(at: .immediate) }
    }
}

#Preview {
    DemoEvidencePlayer(evidence: DemoData.evidence, title: "Finance review")
}
