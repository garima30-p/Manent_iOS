import AVFoundation
import SwiftUI

struct MeetingRecordView: View {
    enum Tab: String, CaseIterable {
        case minutes = "Minutes", actions = "Actions", decisions = "Decisions"
    }

    @Environment(ManentStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let meeting: Meeting
    @State private var tab = Tab.minutes
    @State private var showPeople = false
    @State private var showShare = false
    @State private var showPrivate = false
    @State private var showVidur = false
    @State private var showDetails = false
    @State private var showFollowUp = false
    @State private var showTranscript = false
    @State private var showEditor = false
    @State private var showFormal = false
    @State private var showDelete = false
    @State private var showAddAction = false
    @State private var showAddDecision = false
    @State private var playingEvidence: EvidenceReference?

    private var participants: [MeetingParticipant] { store.participants.filter { $0.meetingID == meeting.id } }
    private var actions: [ActionItem] { store.actions(for: meeting.id) }
    private var suggestions: [String] { store.suggestedActions[meeting.id] ?? [] }
    private var decisions: [MeetingDecision] { store.decisions.filter { $0.meetingID == meeting.id } }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                recordHeader
                peopleCard
                if !suggestions.isEmpty || decisions.contains(where: { $0.review == .suggested }) {
                    reviewBanner
                }
                Picker("Record sections", selection: $tab) {
                    Text("Minutes").tag(Tab.minutes)
                    Text("Actions \(actions.count + suggestions.count)").tag(Tab.actions)
                    Text("Decisions \(decisions.count)").tag(Tab.decisions)
                }
                .pickerStyle(.segmented)
                switch tab {
                case .minutes: minutes
                case .actions: actionList
                case .decisions: decisionList
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 8)
        }
        .background(Color(.systemGroupedBackground))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Vidur", systemImage: "sparkles") { showVidur = true }.tint(.indigo)
            }
            ToolbarItemGroup(placement: .topBarTrailing) {
                Button("Share Minutes", systemImage: "square.and.arrow.up") { showShare = true }
                Menu("More", systemImage: "ellipsis") {
                    Button("Meeting Details", systemImage: "info.circle") { showDetails = true }
                    Button("Schedule Follow-Up", systemImage: "calendar") { showFollowUp = true }
                    Button("Show Transcript", systemImage: "doc") { showTranscript = true }
                    Button("Edit Minutes", systemImage: "pencil") { showEditor = true }
                    Button("Formal Minutes (MoM)", systemImage: "doc.on.doc") { showFormal = true }
                    Button("Delete Meeting", systemImage: "trash", role: .destructive) { showDelete = true }
                }
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { sharingFooter }
        .sheet(isPresented: $showPeople) {
            NavigationStack {
                List(participants) { participant in
                    if let person = store.person(participant.personID) {
                        LabeledContent(person.name, value: attendanceLabel(participant.attendance))
                    }
                }
                .navigationTitle("People")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { showPeople = false } } }
            }
        }
        .sheet(isPresented: $showShare) { DemoMinutesSharingView(meetingID: meeting.id) }
        .sheet(isPresented: $showVidur) { VidurPreview() }
        .sheet(isPresented: $showDetails) {
            NavigationStack {
                Form {
                    LabeledContent("Title", value: meeting.title)
                    LabeledContent("Date & Time", value: dateLabel)
                    if let location = meeting.location { LabeledContent("Location", value: location) }
                    LabeledContent("People", value: String(participants.count))
                }
                .navigationTitle("Meeting Details")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { showDetails = false } } }
            }
        }
        .sheet(isPresented: $showFollowUp) {
            ScheduleView(previousMeetingID: meeting.id, suggestedTitle: "Follow-up: " + meeting.title,
                         people: Set(participants.map(\.personID)))
        }
        .sheet(isPresented: $showTranscript) {
            NavigationStack { MeetingTranscriptView(meetingID: meeting.id) }
        }
        .sheet(isPresented: $showEditor) {
            MinutesSummaryEditor(meetingID: meeting.id,
                text: store.currentMinutes(for: meeting.id)?.sections.first(where: { $0.key == "summary" })?.body ?? "")
        }
        .sheet(isPresented: $showFormal) {
            NavigationStack {
                List {
                    Section(meeting.title) { Text(dateLabel) }
                    ForEach(store.currentMinutes(for: meeting.id)?.sections ?? []) { section in
                        Section(section.title) { Text(section.body) }
                    }
                }
                .navigationTitle("Formal Minutes (MoM)")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { showFormal = false } } }
            }
        }
        .sheet(isPresented: $showAddAction) {
            ActionEditor(action: nil, defaultOwnerID: store.currentPersonID, defaultMeetingID: meeting.id)
        }
        .sheet(isPresented: $showAddDecision) {
            MeetingDecisionEditor(meetingID: meeting.id)
        }
        .sheet(item: $playingEvidence) { evidence in
            DemoEvidencePlayer(evidence: evidence, title: meeting.title)
        }
        .alert("Keep Minutes Private?", isPresented: $showPrivate) {
            Button("Cancel", role: .cancel) { showPrivate = false }
            Button("Keep Private") { store.keepMinutesPrivate(for: meeting.id) }
        } message: {
            Text("These minutes stay on this iPhone. No minutes or task notifications will be sent.")
        }
        .alert("Delete Meeting?", isPresented: $showDelete) {
            Button("Cancel", role: .cancel) { showDelete = false }
            Button("Delete Meeting", role: .destructive) { store.removeDemoMeetingFromLists(meeting.id); dismiss() }
        } message: {
            Text("This meeting will be removed from your demo meeting lists.")
        }
    }

    private var recordHeader: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(meeting.title).font(.largeTitle.bold())
            Text(dateLabel).font(.subheadline).foregroundStyle(.secondary)
            HStack {
                if store.currentMinutes(for: meeting.id) != nil {
                    Text("Draft").foregroundStyle(.orange)
                        .padding(.horizontal, 9).padding(.vertical, 5)
                        .background(.orange.opacity(0.13), in: Capsule())
                }
                if let repeatRule = meeting.recurrence, repeatRule.frequency != .none {
                    Text("Repeats " + repeatRule.frequency.rawValue)
                        .foregroundStyle(.indigo)
                        .padding(.horizontal, 10).padding(.vertical, 5)
                        .background(.indigo.opacity(0.12), in: Capsule())
                }
            }
            .font(.caption.weight(.semibold))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 4)
    }

    private var dateLabel: String {
        guard let start = meeting.actualStart ?? meeting.scheduledStart else { return "Meeting record" }
        var label = start.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated).year())
        label += " · " + start.formatted(.dateTime.hour().minute())
        if let end = meeting.actualEnd ?? meeting.scheduledEnd {
            label += " – " + end.formatted(.dateTime.hour().minute())
            label += " · \(max(0, Int(end.timeIntervalSince(start) / 60))) min"
        }
        return label
    }

    private var peopleCard: some View {
        Button {
            showPeople = true
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("People").font(.headline)
                    Text("\(participants.filter { $0.attendance == .present }.count) present · \(participants.filter { $0.attendance == .onLeave }.count) on leave")
                        .font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                ForEach(Array(participants.prefix(4).enumerated()), id: \.element.id) { index, participant in
                    if let person = store.person(participant.personID) {
                        Text(person.name.split(separator: " ").prefix(2).compactMap(\.first).map(String.init).joined())
                            .font(.caption2.weight(.semibold)).foregroundStyle(.white)
                            .frame(width: 28, height: 28)
                            .background([Color.teal, .pink, .green, .orange][index], in: Circle())
                    }
                }
                Image(systemName: "chevron.right").font(.caption.weight(.semibold)).foregroundStyle(.tertiary)
            }
            .padding(16)
            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 26))
        }
        .buttonStyle(.plain)
    }

    private var reviewBanner: some View {
        HStack(spacing: 12) {
            Image(systemName: "sparkles").foregroundStyle(.indigo)
            let pending = decisions.filter { $0.review == .suggested }.count
            Text("\(suggestions.count) actions and \(pending) decisions need your review")
                .font(.subheadline.weight(.semibold))
            Spacer(minLength: 0)
            Button("Review") { tab = suggestions.isEmpty ? .decisions : .actions }
                .buttonStyle(.borderedProminent).tint(.indigo)
        }
        .padding(.horizontal, 15).padding(.vertical, 12)
        .background(.indigo.opacity(0.10), in: RoundedRectangle(cornerRadius: 24))
    }

    private var minutes: some View {
        VStack(alignment: .leading, spacing: 18) {
            let sections = store.currentMinutes(for: meeting.id)?.sections ?? []
            ForEach(sections) { section in
                VStack(alignment: .leading, spacing: 7) {
                    Text(section.title).font(.headline)
                    Text(section.body).font(.subheadline).lineSpacing(3)
                    ForEach(store.evidence.filter { section.evidenceIDs.contains($0.id) }) { evidence in
                        Button("View source", systemImage: "waveform") { playingEvidence = evidence }
                            .font(.footnote).tint(.indigo)
                    }
                }
            }
            if let agenda = store.meetingAgendas[meeting.id], !agenda.isEmpty {
                Text("Agenda").font(.headline)
                ForEach(Array(agenda.split(separator: "\n").enumerated()), id: \.offset) { index, item in
                    Text("\(index + 1). " + item)
                }
            }
            if sections.isEmpty && (store.meetingAgendas[meeting.id] ?? "").isEmpty {
                Text("No minutes were generated for this meeting.").foregroundStyle(.secondary)
            }
        }
        .padding(20).frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 26))
    }

    private var actionList: some View {
        VStack(alignment: .leading, spacing: 10) {
            if !suggestions.isEmpty {
                HStack {
                    Text("Suggested from the meeting").font(.title3.weight(.semibold))
                    Spacer()
                    Text("\(suggestions.count) to review").font(.caption).foregroundStyle(.secondary)
                }
                ForEach(suggestions, id: \.self) { title in
                    VStack(alignment: .leading, spacing: 9) {
                        Text(title).font(.headline)
                        Text(title == "Send launch checklist to all" ? "For the launch checklist" : "For the Q4 budget")
                            .font(.caption).foregroundStyle(.secondary)
                        HStack {
                            Button("Accept") { store.resolveSuggestion(title, meetingID: meeting.id, accept: true) }
                                .buttonStyle(.borderedProminent).tint(.indigo)
                            Button("Dismiss") { store.resolveSuggestion(title, meetingID: meeting.id, accept: false) }
                                .buttonStyle(.bordered).tint(.primary)
                        }
                    }
                    .recordCard()
                }
            }
            HStack {
                Text("Actions").font(.title3.weight(.semibold))
                Spacer()
                Button("Add", systemImage: "plus") { showAddAction = true }
            }
            ForEach(actions) { action in
                NavigationLink(value: AppRoute.action(action.id)) {
                    HStack {
                        Label(action.title, systemImage: action.status == .done ? "checkmark.circle.fill" : "circle")
                        Spacer()
                        Image(systemName: "chevron.right").font(.caption).foregroundStyle(.tertiary)
                    }.recordCard()
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var decisionList: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Decisions").font(.title3.weight(.semibold))
                Text(String(decisions.count)).font(.caption).foregroundStyle(.secondary)
                Spacer()
                Button("Add", systemImage: "plus") { showAddDecision = true }
            }
            ForEach(decisions) { decision in
                NavigationLink {
                    List {
                        Section("Decision") { Text(decision.text).font(.headline) }
                        LabeledContent("Status", value: decision.status.rawValue.capitalized)
                        if let rationale = decision.rationale { Section("Rationale") { Text(rationale) } }
                        if decision.review == .suggested {
                            Button("Mark Reviewed") { store.reviewDecision(decision.id) }
                        }
                    }
                    .navigationTitle("Decision")
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 9) {
                            Text(decision.text).font(.headline)
                            Text(decision.status.rawValue.capitalized)
                                .font(.caption)
                                .foregroundStyle(decision.status == .agreed ? .green : .orange)
                        }
                        Spacer()
                        Image(systemName: "chevron.right").font(.caption).foregroundStyle(.tertiary)
                    }.recordCard()
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var sharingFooter: some View {
        VStack(spacing: 12) {
            Button("Share Minutes") { showShare = true }
                .buttonStyle(EntryButtonStyle(color: .indigo, foreground: .white))
            if store.privateMinutes.contains(meeting.id) {
                Label("Minutes Kept Private", systemImage: "lock").foregroundStyle(.secondary)
            } else if let recipients = store.sharedRecipients[meeting.id] {
                Text("Demo delivery recorded for \(recipients.count) recipients.").foregroundStyle(.secondary)
            } else {
                Button("Continue Without Sharing") { showPrivate = true }.tint(.indigo)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(.regularMaterial)
    }

    private func attendanceLabel(_ attendance: Attendance) -> String {
        attendance == .onLeave ? "On leave" : attendance.rawValue.capitalized
    }
}

private extension View {
    func recordCard() -> some View {
        padding(16).frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 24))
    }
}

private struct MinutesSummaryEditor: View {
    @Environment(ManentStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let meetingID: UUID
    @State var text: String

    var body: some View {
        NavigationStack {
            Form { Section("Summary") { TextField("Summary", text: $text, axis: .vertical) } }
                .navigationTitle("Edit Minutes")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button("Cancel", systemImage: "xmark") { dismiss() } }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Save", systemImage: "checkmark") { store.editSummary(for: meetingID, text: text); dismiss() }
                            .buttonStyle(.borderedProminent).tint(.indigo)
                    }
                }
        }
    }
}

private struct MeetingDecisionEditor: View {
    @Environment(ManentStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let meetingID: UUID
    @State private var text = ""
    @State private var status = DecisionStatus.agreed

    var body: some View {
        NavigationStack {
            Form {
                TextField("Decision", text: $text, axis: .vertical)
                Picker("Status", selection: $status) {
                    Text("Agreed").tag(DecisionStatus.agreed)
                    Text("Deferred").tag(DecisionStatus.deferred)
                }
            }
            .navigationTitle("Add Decision")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel", systemImage: "xmark") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", systemImage: "checkmark") {
                        store.addMeetingDecision(text, meetingID: meetingID, status: status)
                        dismiss()
                    }
                    .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .buttonStyle(.borderedProminent).tint(.indigo)
                }
            }
        }
    }
}

private struct DemoMinutesSharingView: View {
    @Environment(ManentStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let meetingID: UUID
    @State private var format = "Minutes · PDF"
    @State private var recipients: Set<UUID> = []
    @State private var added: Set<UUID> = []
    @State private var showSomeone = false
    @State private var confirm = false

    private var attendees: [Person] {
        let ids = Set(store.participants.filter { $0.meetingID == meetingID }.map(\.personID)).union(added)
        return store.people.filter { ids.contains($0.id) && $0.email != nil }
    }

    var body: some View {
        NavigationStack {
            List {
                Picker("Format", selection: $format) {
                    ForEach(["Minutes · PDF", "Formal Minutes · PDF", "Minutes · Text"], id: \.self) { Text($0) }
                }
                Section("Attendees") {
                    ForEach(attendees) { person in
                        Button {
                            if recipients.contains(person.id) { recipients.remove(person.id) } else { recipients.insert(person.id) }
                        } label: {
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(person.name).foregroundStyle(.primary)
                                    Text(person.email ?? "").font(.caption).foregroundStyle(.secondary)
                                }
                                Spacer()
                                if recipients.contains(person.id) { Image(systemName: "checkmark").foregroundStyle(.indigo) }
                            }
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(recipients.contains(person.id) ? .isSelected : [])
                    }
                }
                Button("Add someone", systemImage: "plus") { showSomeone = true }
            }
            .navigationTitle("Send Minutes To")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel", systemImage: "xmark") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Continue", systemImage: "checkmark") { confirm = true }
                        .buttonStyle(.borderedProminent).tint(.indigo).disabled(recipients.isEmpty)
                }
            }
        }
        .onAppear { recipients = Set(attendees.map(\.id)) }
        .sheet(isPresented: $showSomeone) {
            NewDemoPersonView { added.insert($0); recipients.insert($0) }
        }
        .alert("Send Minutes?", isPresented: $confirm) {
            Button("Cancel", role: .cancel) { confirm = false }
            Button("Send") { store.shareDemoMinutes(for: meetingID, recipients: recipients); dismiss() }
        } message: {
            Text("\(format) · \(recipients.count) recipients. Delivery is simulated.")
        }
        .presentationDragIndicator(.visible)
    }
}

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

private struct DemoEvidencePlayer: View {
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
