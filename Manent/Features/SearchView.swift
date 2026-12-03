import SwiftUI

struct SearchView: View {
    @Environment(ManentStore.self) private var store
    @State private var query = ""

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
                    browse("Decisions", icon: "checkmark.circle.fill", count: store.decisions.count) {
                        List(store.decisions) { decision in
                            NavigationLink(decision.text, value: AppRoute.meeting(decision.meetingID))
                        }
                    }
                    browse("Action Items", icon: "checklist", count: store.actions.filter { $0.status == .open }.count) {
                        List(store.actions) { action in
                            NavigationLink(action.title, value: AppRoute.action(action.id))
                        }
                    }
                    browse("Transcripts", icon: "text.page", count: store.recordings.count) {
                        List(store.transcripts) { line in
                            NavigationLink(line.text, value: AppRoute.transcript(line.meetingID, line.id))
                        }
                    }
                    browse("Series", icon: "repeat", count: store.series.count) {
                        List(store.series) { series in
                            Section(series.title) {
                                ForEach(store.meetings.filter { $0.seriesID == series.id }) { meeting in
                                    NavigationLink(meeting.title, value: AppRoute.meeting(meeting.id))
                                }
                            }
                        }
                    }
                    browse("People", icon: "person.2.fill", count: store.people.count) {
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
                let results = store.search(query)
                if results.isEmpty {
                    ContentUnavailableView.search(text: query)
                }
                ForEach(results) { result in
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
        .listStyle(.insetGrouped)
        .navigationTitle("Search")
        .searchable(text: $query, prompt: "Meetings, actions, transcripts")
        .onSubmit(of: .search) { store.addRecentQuery(query) }
        .toolbar { ToolbarItem(placement: .topBarTrailing) { ProfileLink() } }
    }

    private func browse<Content: View>(
        _ title: String, icon: String, count: Int, @ViewBuilder content: () -> Content
    ) -> some View {
        NavigationLink {
            content().navigationTitle(title)
        } label: {
            HStack {
                Label(title, systemImage: icon)
                Spacer()
                Text(count, format: .number).foregroundStyle(.secondary)
            }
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
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ContentUnavailableView("Vidur", systemImage: "sparkles",
                                   description: Text("Questions and answers are unavailable in Phase 1."))
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } }
                }
        }
    }
}
