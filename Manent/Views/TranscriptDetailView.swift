import SwiftUI

struct TranscriptDetailView: View {
    @Environment(ManentStore.self) private var store
    let meetingID: UUID
    let segmentID: UUID

    var body: some View {
        if let meeting = store.meeting(meetingID),
           let line = store.transcripts.first(where: { $0.id == segmentID && $0.meetingID == meetingID }) {
            List {
                Section(meeting.title) {
                    Text(line.text)
                    let minutes = Int(line.startSeconds) / 60
                    let seconds = Int(line.startSeconds) % 60
                    Text(String(format: "%d:%02d", minutes, seconds)).foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Transcript")
        } else {
            ContentUnavailableView("Transcript unavailable", systemImage: "text.page")
        }
    }
}

#Preview {
    NavigationStack {
        TranscriptDetailView(meetingID: DemoData.recording.meetingID, segmentID: DemoData.id(45))
            .appDestinations()
    }
    .environment(ManentStore())
}
