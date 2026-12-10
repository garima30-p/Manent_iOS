import SwiftUI
import UniformTypeIdentifiers

struct MeetingsView: View {
    var openSearch: () -> Void = {}
    @Environment(ManentStore.self) private var store
    @State private var showSchedule = false
    @State private var allMeetings: MeetingListSection?
    @State private var showCapture = false
    @State private var showNotice = false
    @State private var startAfterNotice = false
    @State private var showImportPicker = false
    @State private var importFile: ImportFile?
    @State private var processedMeeting: UUID?
    @State private var showVidur = false

    private struct ImportFile: Identifiable {
        let name: String
        var id: String { name }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                if let next = store.upcoming.first {
                    NavigationLink(value: AppRoute.meeting(next.id)) { hero(next) }
                        .buttonStyle(.plain)
                }
                if !store.upcoming.isEmpty {
                    sectionTitle("Coming Up", section: .upcoming)
                    ScrollView(.horizontal) {
                        HStack(spacing: 10) {
                            ForEach(store.upcoming.dropFirst()) { meeting in
                                NavigationLink(value: AppRoute.meeting(meeting.id)) {
                                    upcomingCard(meeting)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .scrollIndicators(.hidden)
                }
                sectionTitle("Recent", section: .earlier)
                VStack(spacing: 0) {
                    ForEach(store.recent) { meeting in
                        NavigationLink(value: AppRoute.meeting(meeting.id)) { meetingRow(meeting) }
                            .buttonStyle(.plain)
                        if meeting.id != store.recent.last?.id { Divider().padding(.leading, 70) }
                    }
                }
                .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 26))
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 60)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Meetings")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Vidur", systemImage: "sparkles") { showVidur = true }
            }
            ToolbarItem(placement: .topBarTrailing) { ProfileLink() }
        }
        .overlay(alignment: .bottomTrailing) {
            Menu {
                Button("New Recording", systemImage: "mic") {
                    if store.capture != nil || store.skipsRecordingNotice {
                        startCapture()
                    } else {
                        showNotice = true
                    }
                }
                Button("Schedule Meeting", systemImage: "calendar.badge.plus") { showSchedule = true }
                Button("Import Audio", systemImage: "square.and.arrow.down") { showImportPicker = true }
            } label: {
                Image(systemName: "plus").font(.title2.weight(.medium))
                    .foregroundStyle(.white)
                    .frame(width: 48, height: 48)
                    .background(Color.indigo.gradient, in: Circle())
            }
            .accessibilityLabel("Create")
            .padding(14)
        }
        .sheet(isPresented: $showSchedule) { ScheduleView() }
        .sheet(isPresented: $showVidur) { VidurPreview() }
        .fileImporter(isPresented: $showImportPicker, allowedContentTypes: [.audio]) { result in
            if case .success(let url) = result { importFile = ImportFile(name: url.lastPathComponent) }
        }
        .sheet(item: $importFile) { file in
            DemoImportView(filename: file.name) { processedMeeting = $0 }
        }
        .sheet(isPresented: $showNotice, onDismiss: {
            if startAfterNotice { startAfterNotice = false; startCapture() }
        }) {
            RecordingNoticeView { startAfterNotice = true }
        }
        .fullScreenCover(isPresented: $showCapture) {
            DemoCaptureView { processedMeeting = $0 }
        }
        .fullScreenCover(item: $allMeetings) { section in
            AllMeetingsView(section: section, onSearch: { allMeetings = nil; openSearch() })
        }
        .safeAreaInset(edge: .top) {
            if let capture = store.capture {
                Button {
                    showCapture = true
                } label: {
                    Label(capture.resumedAt == nil ? "Resume Recording" : "Recording", systemImage: "waveform")
                        .frame(maxWidth: .infinity)
                        .padding(8)
                }
                .background(.regularMaterial)
            }
        }
        .navigationDestination(item: $processedMeeting) { id in
            MeetingDetailView(id: id)
        }
    }

    private func startCapture() {
        store.beginDemoCapture(meetingID: nil, title: "New Recording")
        showCapture = true
    }

    private func sectionTitle(_ title: String, section: MeetingListSection) -> some View {
        HStack {
            Text(title).font(.title3.weight(.semibold))
            Spacer()
            Button("See All") { allMeetings = section }
        }
        .padding(.horizontal, 16)
    }

    private func hero(_ meeting: Meeting) -> some View {
        let attendees = store.participants.filter { $0.meetingID == meeting.id }.compactMap { store.person($0.personID) }
        return VStack(alignment: .leading, spacing: 6) {
            Text(leadTime(meeting)).font(.caption.weight(.semibold))
            Text(meeting.title).font(.title.bold())
            if let start = meeting.scheduledStart, let end = meeting.scheduledEnd {
                Text("\(start.formatted(.dateTime.hour().minute())) – \(end.formatted(.dateTime.hour().minute()))"
                     + (meeting.recurrence?.frequency == .weekly ? " · Repeats weekly" : ""))
                    .font(.subheadline)
            }
            Spacer(minLength: 12)
            HStack(spacing: 6) {
                if !attendees.isEmpty {
                    HStack(spacing: -5) {
                        ForEach(attendees.prefix(3)) { person in
                            let initials = person.name.split(separator: " ").prefix(2).compactMap(\.first)
                            Text(String(initials)).font(.caption2.bold())
                                .frame(width: 30, height: 30)
                                .background(avatarColor(person), in: Circle())
                        }
                        if attendees.count > 3 {
                            Text("+\(attendees.count - 3)").font(.caption2.bold())
                                .frame(width: 30, height: 30)
                                .background(.gray, in: Circle())
                        }
                    }
                    Text(attendees.prefix(2).map { $0.name.components(separatedBy: " ")[0] }.joined(separator: ", ")
                         + (attendees.count > 2 ? " and \(attendees.count - 2) others" : ""))
                        .font(.caption)
                }
                Spacer()
                Image(systemName: "chevron.right")
            }
        }
        .padding(20)
        .frame(minHeight: 168)
        .foregroundStyle(.white)
        .background {
            RoundedRectangle(cornerRadius: 28).fill(
                LinearGradient(colors: [Color(red: 0.23, green: 0.18, blue: 0.85),
                                        Color(red: 0.44, green: 0.23, blue: 0.94),
                                        Color(red: 0.18, green: 0.48, blue: 0.95)],
                               startPoint: .topLeading, endPoint: .bottom)
            )
            .overlay {
                RoundedRectangle(cornerRadius: 28).fill(
                    RadialGradient(colors: [.pink.opacity(0.52), .clear], center: .trailing,
                                   startRadius: 15, endRadius: 235)
                )
            }
        }
    }

    private func leadTime(_ meeting: Meeting) -> String {
        guard let start = meeting.scheduledStart else { return "UP NEXT" }
        let minutes = Int(start.timeIntervalSince(store.now) / 60)
        return (1...60).contains(minutes) ? "UP NEXT · IN \(minutes) MIN" : "UP NEXT"
    }

    private func avatarColor(_ person: Person) -> Color {
        switch person.id {
        case DemoData.id(4): .orange
        case DemoData.id(5): .green
        default: .cyan
        }
    }

    private func upcomingCard(_ meeting: Meeting) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(meeting.scheduledStart?.formatted(.dateTime.weekday(.abbreviated).day()).uppercased() ?? "")
                .font(.caption.weight(.medium)).foregroundStyle(.red)
            Text(meeting.title).font(.headline)
            Spacer(minLength: 8)
            Text(meeting.scheduledStart?.formatted(.dateTime.hour().minute()) ?? "")
                .font(.subheadline).foregroundStyle(.secondary)
        }
        .padding(16)
        .frame(width: 162, alignment: .leading)
        .frame(minHeight: 124, alignment: .topLeading)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 22))
    }

    private func meetingRow(_ meeting: Meeting) -> some View {
        HStack(spacing: 16) {
            if let date = meeting.actualStart {
                VStack(spacing: 0) {
                    Text(date.formatted(.dateTime.month(.abbreviated)).uppercased())
                        .font(.caption2.weight(.semibold)).foregroundStyle(.red)
                    Text(date.formatted(.dateTime.day())).font(.headline)
                }
                .frame(width: 38, height: 42)
                .background(Color(.secondarySystemFill), in: RoundedRectangle(cornerRadius: 10))
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(meeting.title)
                Text(summary(for: meeting)).font(.subheadline)
                    .foregroundStyle(meeting.state == .needsSpeakerReview ? Color.orange : .secondary)
            }
            Spacer()
            Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(.tertiary)
        }
        .padding(.horizontal, 16)
        .frame(minHeight: 68)
        .contentShape(Rectangle())
    }

    private func summary(for meeting: Meeting) -> String {
        if meeting.state == .needsSpeakerReview { return "Needs speaker review" }
        if store.currentMinutes(for: meeting.id)?.state == .draft { return "Draft minutes" }
        let open = store.actions(for: meeting.id).filter { $0.status == .open }.count
        if open > 0 { return "\(open) open " + (open == 1 ? "action" : "actions") }
        if let start = meeting.actualStart, let end = meeting.actualEnd {
            return "\(Int(end.timeIntervalSince(start) / 60)) min"
        }
        return "Meeting record"
    }
}

#Preview {
    NavigationStack {
        MeetingsView()
            .appDestinations()
    }
    .environment(ManentStore())
}
