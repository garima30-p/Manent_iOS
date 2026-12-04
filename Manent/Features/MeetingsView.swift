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

private enum MeetingListSection: String, Identifiable, CaseIterable {
    case upcoming = "Upcoming"
    case earlier = "Earlier"
    var id: Self { self }
}

private struct AllMeetingsView: View {
    @Environment(ManentStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State var section: MeetingListSection
    let onSearch: () -> Void

    var body: some View {
        NavigationStack {
            List {
                Picker("Meetings", selection: $section) {
                    ForEach(MeetingListSection.allCases) { Text($0.rawValue).tag($0) }
                }
                .pickerStyle(.segmented)
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets())
                Section {
                    ForEach(section == .upcoming ? store.upcoming : store.recent) { meeting in
                        NavigationLink(value: AppRoute.meeting(meeting.id)) {
                            HStack(spacing: 16) {
                                if let date = meeting.scheduledStart ?? meeting.actualStart {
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
                                    Text(meeting.recurrence?.frequency == .weekly ? "Repeats weekly" :
                                         "\(store.participants.filter { $0.meetingID == meeting.id }.count) people")
                                        .font(.subheadline).foregroundStyle(.secondary)
                                }
                                Spacer()
                                if let date = meeting.scheduledStart ?? meeting.actualStart {
                                    Text(date, format: .dateTime.hour().minute())
                                        .font(.subheadline).foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("All Meetings")
            .navigationBarTitleDisplayMode(.inline)
            .appDestinations()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Back", systemImage: "chevron.left") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Search", systemImage: "magnifyingglass", action: onSearch)
                }
            }
        }
    }
}

struct ScheduleView: View {
    @Environment(ManentStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let meetingID: UUID?
    let previousMeetingID: UUID?
    @State private var title: String
    @State private var start: Date
    @State private var end: Date
    @State private var recurrence: RepeatFrequency
    @State private var addToCalendar: Bool
    @State private var people: Set<UUID>
    @State private var agenda: String
    @State private var showDates = false
    @State private var showPeople = false

    init(meeting: Meeting? = nil, previousMeetingID: UUID? = nil, suggestedTitle: String = "",
         people: Set<UUID> = [], agenda: String = "") {
        meetingID = meeting?.id
        self.previousMeetingID = previousMeetingID
        _title = State(initialValue: meeting?.title ?? suggestedTitle)
        _start = State(initialValue: meeting?.scheduledStart ?? DemoData.now.addingTimeInterval(3600))
        _end = State(initialValue: meeting?.scheduledEnd ?? DemoData.now.addingTimeInterval(6300))
        _recurrence = State(initialValue: meeting?.recurrence?.frequency ?? .none)
        _addToCalendar = State(initialValue: meeting == nil || meeting?.calendarEventID != nil)
        _people = State(initialValue: people)
        _agenda = State(initialValue: agenda)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Meeting") { TextField("Title", text: $title) }
                Section {
                    Button { showDates = true } label: {
                        LabeledContent {
                            Text(start.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated).hour().minute()))
                                .foregroundStyle(.indigo)
                        } label: {
                            Label("Date", systemImage: "calendar")
                        }
                    }
                    .popover(isPresented: $showDates, arrowEdge: .top) {
                        ScheduleDatePicker(start: $start, end: $end)
                            .presentationCompactAdaptation(.popover)
                    }
                    Picker(selection: $recurrence) {
                        Text("Never").tag(RepeatFrequency.none)
                        Text("Daily").tag(RepeatFrequency.daily)
                        Text("Weekly").tag(RepeatFrequency.weekly)
                        Text("Monthly").tag(RepeatFrequency.monthly)
                        Text("Yearly").tag(RepeatFrequency.yearly)
                    } label: {
                        Label("Repeat", systemImage: "repeat")
                    }
                    NavigationLink {
                        Form { TextField("Agenda", text: $agenda, axis: .vertical) }
                            .navigationTitle("Agenda")
                    } label: {
                        LabeledContent {
                            Text(agenda.isEmpty ? "Add" : "Edit")
                        } label: {
                            Label("Agenda", systemImage: "list.bullet")
                        }
                    }
                }
                Section("People") {
                    if let organizer = store.person(store.currentPersonID) {
                        LabeledContent(organizer.name, value: "Organizer")
                    }
                    ForEach(store.people.filter { people.contains($0.id) }) { Text($0.name) }
                    Button { showPeople = true } label: {
                        Label("Add People", systemImage: "plus")
                    }
                }
                Section("Options") {
                    Toggle("Add to Apple Calendar", isOn: $addToCalendar)
                        .accessibilityHint("Demo only")
                }
            }
            .sheet(isPresented: $showPeople) { SchedulePeoplePicker(selection: $people) }
            .navigationTitle(meetingID == nil ? "New Meeting" : "Edit Meeting")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel", systemImage: "xmark") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", systemImage: "checkmark") {
                        if store.schedule(id: meetingID, title: title, start: start, end: end, repeatFrequency: recurrence,
                                          people: people, addToCalendar: addToCalendar, agenda: agenda, previousMeetingID: previousMeetingID) { dismiss() }
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.indigo)
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || end <= start)
                }
            }
        }
        .presentationDragIndicator(.visible)
    }
}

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
