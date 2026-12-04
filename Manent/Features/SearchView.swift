import SwiftUI

struct SearchView: View {
    @Environment(ManentStore.self) private var store
    @State private var query = ""
    @State private var scope: SearchScope = .all

    var body: some View {
        List {
            if query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                Section("Recent") {
                    ForEach(store.recentQueries, id: \.self) { recent in
                        Button {
                            query = recent
                        } label: {
                            Label {
                                Text(recent).foregroundStyle(.primary)
                            } icon: {
                                Image("SearchIconClockRecent").resizable().scaledToFit().frame(width: 21, height: 21)
                            }
                        }
                    }
                }
                Section("Browse") {
                    browse("Decisions", icon: "checkmark.circle.fill", color: .indigo, count: store.decisions.count) {
                        List(store.decisions) { decision in
                            NavigationLink(decision.text, value: AppRoute.meeting(decision.meetingID))
                        }
                    }
                    browse("Action Items", icon: "checklist", color: .orange, count: store.actions.filter { $0.status == .open }.count) {
                        List(store.actions) { action in
                            NavigationLink(action.title, value: AppRoute.action(action.id))
                        }
                    }
                    browse("Transcripts", icon: "text.page", color: .teal, count: store.recordings.count) {
                        List(store.transcripts) { line in
                            NavigationLink(line.text, value: AppRoute.transcript(line.meetingID, line.id))
                        }
                    }
                    browse("Series", icon: "repeat", color: .pink, count: store.series.count) {
                        List(store.series) { series in
                            Section(series.title) {
                                ForEach(store.meetings.filter { $0.seriesID == series.id }) { meeting in
                                    NavigationLink(meeting.title, value: AppRoute.meeting(meeting.id))
                                }
                            }
                        }
                    }
                    browse("People", icon: "person.2.fill", color: .indigo, count: store.people.count) {
                        List(store.people) { person in
                            Section(person.name) {
                                ForEach(store.actions.filter { $0.ownerID == person.id }) { action in
                                    NavigationLink(action.title, value: AppRoute.action(action.id))
                                }
                            }
                        }
                    }
                }
            } else {
                Picker("Results", selection: $scope) {
                    ForEach([SearchScope.all, .meetings, .actions, .transcripts], id: \.self) {
                        Text($0.rawValue.capitalized).tag($0)
                    }
                }
                .pickerStyle(.segmented)
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets())

                let results = store.search(query)
                let groups = [SearchScope.meetings, .transcripts, .actions]
                    .filter { scope == .all || scope == $0 }
                if !results.contains(where: { groups.contains(category(for: $0.target)) }) {
                    ContentUnavailableView.search(text: query)
                }
                ForEach(groups, id: \.self) { group in
                    let matches = results.filter { category(for: $0.target) == group }
                    if !matches.isEmpty {
                        Section(group.rawValue.capitalized) {
                            ForEach(matches) { result in
                                NavigationLink(value: route(for: result.target)) {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(result.title)
                                        if let excerpt = result.excerpt {
                                            Text(excerpt).font(.subheadline).foregroundStyle(.secondary)
                                        }
                                    }
                                }
                                .simultaneousGesture(TapGesture().onEnded { store.addRecentQuery(query) })
                            }
                        }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Search")
        .searchable(text: $query, prompt: "Meetings, actions, transcripts")
        .onSubmit(of: .search) { store.addRecentQuery(query) }
        .toolbar { ToolbarItem(placement: .topBarTrailing) { ProfileLink() } }
    }

    private func browse<Content: View>(
        _ title: String, icon: String, color: Color, count: Int, @ViewBuilder content: () -> Content
    ) -> some View {
        NavigationLink {
            content().navigationTitle(title)
        } label: {
            HStack {
                Label {
                    Text(title)
                } icon: {
                    Image(systemName: icon)
                        .font(.system(size: 16))
                        .foregroundStyle(.white)
                        .frame(width: 30, height: 30)
                        .background(color, in: RoundedRectangle(cornerRadius: 8))
                }
                Spacer()
                Text(count, format: .number).foregroundStyle(.secondary)
            }
        }
    }

    private func category(for target: SearchTarget) -> SearchScope {
        switch target {
        case .meeting: .meetings
        case .action: .actions
        case .transcript: .transcripts
        }
    }

    private func route(for target: SearchTarget) -> AppRoute {
        switch target {
        case .meeting(let id): .meeting(id)
        case .action(let id): .action(id)
        case .transcript(let meeting, let segment): .transcript(meeting, segment)
        }
    }
}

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

struct ProfileLink: View {
    var body: some View {
        NavigationLink(value: AppRoute.profile) {
            Image("TabsAvatarDefaultIOsPerson").resizable().scaledToFit().frame(width: 32, height: 32)
        }
        .accessibilityLabel("Profile and Settings")
    }
}

struct ProfileView: View {
    @Environment(ManentStore.self) private var store

    var body: some View {
        List {
            Section("Personal") {
                Text(store.person(store.currentPersonID)?.name ?? store.workspace.name)
                LabeledContent("Workspace", value: store.workspace.name)
                LabeledContent("Meetings", value: store.meetings.count.formatted())
                LabeledContent("Open Actions", value: store.actions.filter { $0.status == .open }.count.formatted())
            }
            Section("Demo Session") {
                Text(store.account?.email ?? store.account?.provider.rawValue.capitalized ?? "Guest")
                Button("Back to Welcome") { store.signOut() }
            }
        }
        .navigationTitle("Profile")
    }
}

struct VidurPreview: View {
    @Environment(ManentStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var query = ""
    @State private var question: String?
    @State private var source: EvidenceReference?
    @State private var relatedAction: ActionItem?
    @State private var noEvidence = false

    private let suggestions = ["What did we decide on launch?", "What does Maya owe me?", "Summarize this week"]

    var body: some View {
        NavigationStack {
            List {
                if let question {
                    Section {
                        Text(question)
                            .foregroundStyle(.white)
                            .padding(14)
                            .background(.indigo, in: Capsule())
                            .frame(maxWidth: .infinity, alignment: .trailing)
                            .listRowBackground(Color.clear)
                        VStack(alignment: .leading, spacing: 12) {
                            Label("Vidur", systemImage: "sparkles").font(.headline)
                            if let source {
                                Text("The launch date is pending the Q4 budget review.")
                                Text("Sources").font(.caption).foregroundStyle(.secondary)
                                if let segment = source.segmentIDs.first {
                                    NavigationLink(value: AppRoute.transcript(source.meetingID, segment)) {
                                        Label(store.meeting(source.meetingID)?.title ?? "Transcript", systemImage: "waveform")
                                            .foregroundStyle(.indigo)
                                    }
                                }
                            } else if let relatedAction {
                                Text(relatedAction.title)
                            } else if noEvidence {
                                Text("I couldn’t find evidence for this in your meetings.")
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .padding(.vertical, 6)
                    }
                    if let relatedAction {
                        Section("Related Actions") {
                            NavigationLink(relatedAction.title, value: AppRoute.action(relatedAction.id))
                        }
                    }
                } else {
                    Section {
                        Label {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Ask about your meetings").font(.headline)
                                Text("Answers come from this iPhone and link to the moment it was said.")
                                    .font(.footnote).foregroundStyle(.secondary)
                            }
                        } icon: {
                            Image(systemName: "sparkles").foregroundStyle(.indigo)
                        }
                        .padding(.vertical, 8)
                        .listRowBackground(Color.indigo.opacity(0.08))
                    }
                    Section("Suggested") {
                        ForEach(suggestions, id: \.self) { prompt in
                            Button { ask(prompt) } label: { Label(prompt, systemImage: "sparkles") }
                        }
                    }
                    Section("Recent") {
                        Button { ask("Was the budget approved?") } label: {
                            Label("Was the budget approved?", systemImage: "clock")
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Vidur")
            .navigationBarTitleDisplayMode(.inline)
            .appDestinations()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Close", systemImage: "xmark") { dismiss() } }
            }
            .safeAreaInset(edge: .bottom) {
                HStack {
                    Image(systemName: "sparkles").foregroundStyle(.indigo)
                    TextField(question == nil ? "Ask about your meetings" : "Ask a follow-up", text: $query)
                        .submitLabel(.send)
                        .onSubmit { ask(query) }
                }
                .padding(14)
                .background(.regularMaterial, in: Capsule())
                .padding(.horizontal, 24)
                .padding(.vertical, 8)
            }
        }
        .presentationDragIndicator(.visible)
    }

    private func ask(_ text: String) {
        let text = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        question = text
        query = ""
        source = nil
        relatedAction = nil
        let words = text.lowercased().split(whereSeparator: { !$0.isLetter })
        if words.contains("budget") || words.contains("launch") {
            source = store.evidence.first { $0.excerpt.localizedCaseInsensitiveContains("budget") }
        } else if words.contains("maya") {
            relatedAction = store.actions.first { action in
                action.status == .open && action.ownerID.flatMap(store.person)?.name == "Maya Rao"
            }
        }
        noEvidence = source == nil && relatedAction == nil
    }
}
