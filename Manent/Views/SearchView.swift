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

#Preview {
    NavigationStack {
        SearchView()
            .appDestinations()
    }
    .environment(ManentStore())
}
