import SwiftUI
import UniformTypeIdentifiers
import PhotosUI

struct DemoProcessingView: View {
    @Environment(ManentStore.self) private var store
    let job: ProcessingJob

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    Label(job.state == .failed ? "Couldn’t finish the minutes" : "Writing minutes…",
                          systemImage: job.state == .failed ? "exclamationmark.triangle.fill" : "sparkles")
                        .font(.headline)
                    if let failure = job.failureMessage {
                        Text(failure).font(.subheadline)
                    } else {
                        ProgressView(value: job.progress).tint(.indigo)
                        Text("Preparing the demo minutes.").font(.footnote).foregroundStyle(.secondary)
                    }
                }
                .padding(.vertical, 12)
                .listRowBackground(job.state == .failed ? Color.red.opacity(0.09) : Color.indigo.opacity(0.09))
            }
            Section("Progress") {
                Label("Recording saved", systemImage: "checkmark.circle.fill")
                LabeledContent("Transcript", value: job.progress >= 0.4 ? "Done" : "Working")
                LabeledContent("Speakers found", value: job.progress >= 0.6 ? "\(store.speakerTracks.filter { $0.meetingID == job.meetingID }.count) voices" : "Waiting")
                LabeledContent("Minutes, decisions, actions", value: job.state == .failed ? "Failed" : "Working")
            }
            if job.state == .failed {
                Section {
                    Button("Try Again") { store.retryDemoProcessing(for: job.meetingID) }
                        .buttonStyle(EntryButtonStyle(color: .indigo, foreground: .white))
                }
                .listRowBackground(Color.clear)
                NavigationLink("Open Transcript") { MeetingTranscriptView(meetingID: job.meetingID) }
            } else if job.progress >= 0.6 {
                Section("Next") {
                    NavigationLink("Name the last voice") { SpeakerReviewView(meetingID: job.meetingID) }
                }
            }
        }
        .listStyle(.insetGrouped)
        .task(id: job.attempt) {
            guard job.state == .queued || job.state == .running else { return }
            let start = Int(job.progress * 5)
            guard start < 5 else { return }
            for step in (start + 1)...5 {
                do { try await Task.sleep(for: .milliseconds(850)) } catch { return }
                store.updateDemoProcessing(for: job.meetingID, progress: Double(step) / 5)
            }
        }
    }
}

#Preview {
    let job = ProcessingJob(
        id: DemoData.id(50),
        meetingID: DemoData.recording.meetingID,
        recordingID: DemoData.recording.id,
        stage: .transcription,
        state: .queued,
        progress: 0.35,
        attempt: 0
    )
    return NavigationStack {
        DemoProcessingView(job: job)
            .navigationTitle("Finance review")
    }
    .environment(ManentStore())
}
