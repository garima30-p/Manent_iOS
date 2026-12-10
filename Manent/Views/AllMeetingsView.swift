import SwiftUI
import UniformTypeIdentifiers

enum MeetingListSection: String, Identifiable, CaseIterable {
    case upcoming = "Upcoming"
    case earlier = "Earlier"
    var id: Self { self }
}

struct AllMeetingsView: View {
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

#Preview {
    AllMeetingsView(section: .upcoming, onSearch: {})
        .environment(ManentStore())
}
