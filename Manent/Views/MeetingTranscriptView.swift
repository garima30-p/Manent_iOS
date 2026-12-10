import AVFoundation
import SwiftUI

struct MeetingTranscriptView: View {
    @Environment(ManentStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let meetingID: UUID
    @State private var query = ""
    @State private var unclearOnly = false
    @State private var selection: EvidenceReference?

    var body: some View {
        List {
            ForEach(store.transcripts.filter { line in
                line.meetingID == meetingID && !line.excluded && (!unclearOnly || line.unclear)
                    && (query.isEmpty || line.text.localizedCaseInsensitiveContains(query))
            }) { line in
                let speaker = store.speakerTracks.first { $0.id == line.speakerTrackID }
                Button {
                    selection = store.evidence.first { $0.segmentIDs.contains(line.id) }
                } label: {
                    VStack(alignment: .leading, spacing: 5) {
                        Text(speaker.flatMap(store.nameForSpeaker)?.name ?? speaker?.label ?? "Speaker")
                            .font(.subheadline.weight(.semibold))
                        Text(line.text).foregroundStyle(.primary)
                        if line.unclear {
                            Label("Unclear passage", systemImage: "exclamationmark.triangle")
                                .font(.caption).foregroundStyle(.orange)
                        }
                    }
                }
                .buttonStyle(.plain)
            }
        }
        .navigationTitle("Transcript")
        .navigationBarTitleDisplayMode(.inline)
        .searchable(text: $query, prompt: "Search Transcript")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu("Filter", systemImage: "line.3.horizontal.decrease") {
                    Toggle("Unclear Passages", isOn: $unclearOnly)
                }
            }
        }
        .sheet(item: $selection) { DemoEvidencePlayer(evidence: $0, title: store.meeting(meetingID)?.title ?? "Transcript") }
    }
}

#Preview {
    NavigationStack {
        MeetingTranscriptView(meetingID: DemoData.recording.meetingID)
            .appDestinations()
    }
    .environment(ManentStore())
}
