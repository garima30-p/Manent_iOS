import SwiftUI
import UniformTypeIdentifiers

struct MeetingDetailView: View {
    @Environment(ManentStore.self) private var store
    let id: UUID
    @State private var showEdit = false
    @State private var showCapture = false
    @State private var showNotice = false
    @State private var startAfterNotice = false
    @State private var showVidur = false

    var body: some View {
        if let meeting = store.meeting(id) {
            if let job = store.jobs.first(where: { $0.meetingID == id && $0.state != .succeeded }) {
                DemoProcessingView(job: job).navigationTitle(meeting.title)
            } else if meeting.state == .scheduled {
                preparation(for: meeting)
            } else if meeting.state == .needsSpeakerReview && store.jobs.contains(where: { $0.meetingID == id }) {
                SpeakerReviewView(meetingID: id, staysOnRecord: true)
            } else {
                MeetingRecordView(meeting: meeting)
            }
        } else {
            ContentUnavailableView("Meeting unavailable", systemImage: "calendar")
        }
    }

    private func preparation(for meeting: Meeting) -> some View {
        let attendees = store.participants.filter { $0.meetingID == id }
        return List {
            Section("Agenda") {
                let items = (store.meetingAgendas[id] ?? "").split(separator: "\n")
                ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                    LabeledContent("\(index + 1)", value: String(item))
                }
                Button("Edit") { showEdit = true }
            }
            if let previous = meeting.previousMeetingID {
                Section("Open From Last Time") {
                    ForEach(store.actions(for: previous).filter { $0.status == .open }) { action in
                        NavigationLink(action.title, value: AppRoute.action(action.id))
                    }
                }
            }
            Section("People") {
                ForEach(attendees) { participant in
                    if let person = store.person(participant.personID) { Text(person.name) }
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle(meeting.title)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Vidur", systemImage: "sparkles") { showVidur = true }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Menu("More", systemImage: "ellipsis") {
                    Button("Edit Meeting", systemImage: "pencil") { showEdit = true }
                }
            }
        }
        .safeAreaInset(edge: .bottom) {
            Button("Start Recording") {
                if store.capture != nil || store.skipsRecordingNotice {
                    startCapture(meeting)
                } else {
                    showNotice = true
                }
            }
                .buttonStyle(EntryButtonStyle(color: .indigo, foreground: .white))
                .padding(.horizontal, 23)
                .padding(.vertical, 8)
        }
        .sheet(isPresented: $showEdit) {
            ScheduleView(meeting: meeting, people: Set(attendees.map(\.personID)), agenda: store.meetingAgendas[id] ?? "")
        }
        .sheet(isPresented: $showVidur) { VidurPreview() }
        .sheet(isPresented: $showNotice, onDismiss: {
            if startAfterNotice { startAfterNotice = false; startCapture(meeting) }
        }) {
            RecordingNoticeView { startAfterNotice = true }
        }
        .fullScreenCover(isPresented: $showCapture) {
            DemoCaptureView()
        }
    }

    private func startCapture(_ meeting: Meeting) {
        store.beginDemoCapture(meetingID: id, title: meeting.title)
        showCapture = true
    }

}

#Preview {
    NavigationStack {
        MeetingDetailView(id: DemoData.id(11))
            .appDestinations()
    }
    .environment(ManentStore())
}
