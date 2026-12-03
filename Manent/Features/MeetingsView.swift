import SwiftUI

struct MeetingsView: View {
    @Environment(ManentStore.self) private var store
    @State private var showSchedule = false
    @State private var showAll = false
    @State private var showVidur = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                if let next = store.upcoming.first {
                    NavigationLink(value: AppRoute.meeting(next.id)) { hero(next) }
                        .buttonStyle(.plain)
                }
                if !store.upcoming.isEmpty {
                    sectionTitle("Coming Up")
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
                sectionTitle("Recent")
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
                Button("New Recording", systemImage: "mic") {}.disabled(true)
                Button("Schedule Meeting", systemImage: "calendar.badge.plus") { showSchedule = true }
                Button("Import Audio", systemImage: "square.and.arrow.down") {}.disabled(true)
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
        .fullScreenCover(isPresented: $showAll) {
            NavigationStack {
                List {
                    Section("Upcoming") {
                        ForEach(store.upcoming) { meeting in
                            NavigationLink(meeting.title, value: AppRoute.meeting(meeting.id))
                        }
                    }
                    Section("Earlier") {
                        ForEach(store.recent) { meeting in
                            NavigationLink(meeting.title, value: AppRoute.meeting(meeting.id))
                        }
                    }
                }
                .navigationTitle("All Meetings")
                .appDestinations()
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done") { showAll = false }
                    }
                }
            }
        }
    }

    private func sectionTitle(_ title: String) -> some View {
        HStack {
            Text(title).font(.title3.weight(.semibold))
            Spacer()
            Button("See All") { showAll = true }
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

private struct ScheduleView: View {
    @Environment(ManentStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var start = DemoData.now.addingTimeInterval(3600)
    @State private var end = DemoData.now.addingTimeInterval(6300)

    var body: some View {
        NavigationStack {
            Form {
                TextField("Meeting title", text: $title)
                DatePicker("Starts", selection: $start)
                DatePicker("Ends", selection: $end)
            }
            .navigationTitle("New Meeting")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Schedule") {
                        store.schedule(title: title, start: start, end: end)
                        dismiss()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || end <= start)
                }
            }
        }
    }
}

struct MeetingDetailView: View {
    @Environment(ManentStore.self) private var store
    let id: UUID

    var body: some View {
        if let meeting = store.meeting(id) {
            List {
                if let start = meeting.actualStart ?? meeting.scheduledStart {
                    Section("Meeting Details") { Text(start.formatted(date: .abbreviated, time: .shortened)) }
                }
                let attendees = store.participants.filter { $0.meetingID == id }
                if !attendees.isEmpty {
                    Section("People") {
                        ForEach(attendees) { participant in
                            if let person = store.person(participant.personID) { Text(person.name) }
                        }
                    }
                }
                if let minutes = store.currentMinutes(for: id) {
                    Section(minutes.state == .draft ? "Draft Minutes" : "Minutes") {
                        ForEach(minutes.sections) { section in
                            Text(section.body)
                            ForEach(store.evidence.filter { section.evidenceIDs.contains($0.id) }) { evidence in
                                if let segment = evidence.segmentIDs.first {
                                    NavigationLink("View source", value: AppRoute.transcript(id, segment))
                                }
                            }
                        }
                    }
                }
                Section("Actions") {
                    let actions = store.actions(for: id)
                    if actions.isEmpty { Text("No actions").foregroundStyle(.secondary) }
                    ForEach(actions) { action in
                        NavigationLink(action.title, value: AppRoute.action(action.id))
                    }
                }
                let decisions = store.decisions.filter { $0.meetingID == id }
                if !decisions.isEmpty {
                    Section("Decisions") { ForEach(decisions) { Text($0.text) } }
                }
                let transcript = store.transcripts.filter { $0.meetingID == id && !$0.excluded }
                if !transcript.isEmpty {
                    Section("Transcript") {
                        ForEach(transcript) { line in
                            NavigationLink(line.text, value: AppRoute.transcript(id, line.id))
                        }
                    }
                }
            }
            .navigationTitle(meeting.title)
        } else {
            ContentUnavailableView("Meeting unavailable", systemImage: "calendar")
        }
    }
}
