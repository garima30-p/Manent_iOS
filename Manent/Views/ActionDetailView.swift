import SwiftUI

struct ActionDetailView: View {
    @Environment(ManentStore.self) private var store
    @State private var confirm = false
    @State private var showEdit = false
    @State private var showReminder = false
    let id: UUID

    var body: some View {
        if let action = store.action(id) {
            List {
                Section {
                    LabeledContent("Owner", value: action.ownerID.flatMap(store.person)?.name ?? "Unassigned")
                    LabeledContent("Due", value: action.dueAt?.formatted(date: .abbreviated, time: .omitted) ?? "No due date")
                    if let meeting = action.meetingID.flatMap(store.meeting) {
                        NavigationLink(value: AppRoute.meeting(meeting.id)) {
                            LabeledContent("Meeting", value: meeting.title)
                        }
                    }
                } header: {
                    VStack(alignment: .leading, spacing: 5) {
                        if action.isOverdue(at: store.now, calendar: store.calendar) {
                            Text("Overdue").font(.subheadline.weight(.medium)).foregroundStyle(.red)
                        }
                        Text(action.title).font(.title.bold()).foregroundStyle(.primary)
                    }
                    .textCase(nil)
                }
                let sources = store.evidence.filter { action.evidenceIDs.contains($0.id) }
                if !sources.isEmpty {
                    Section("Said in the Meeting") {
                        ForEach(sources) { source in
                            if let segment = source.segmentIDs.first {
                                NavigationLink(source.excerpt, value: AppRoute.transcript(source.meetingID, segment))
                            }
                        }
                    }
                }
                Section("Notes") {
                    Button(action.notes ?? "Add a note") { showEdit = true }
                }
            }
            .listStyle(.insetGrouped)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu("More", systemImage: "ellipsis") {
                        Button("Edit Action", systemImage: "pencil") { showEdit = true }
                    }
                }
            }
            .safeAreaInset(edge: .bottom) {
                VStack(spacing: 8) {
                    Button(action.status == .done ? "Reopen Action" : "Mark as Done") {
                        if action.status == .open, let owner = action.ownerID, owner != store.currentPersonID {
                            confirm = true
                        } else {
                            store.toggleAction(id)
                        }
                    }
                    .buttonStyle(EntryButtonStyle(color: .indigo, foreground: .white))
                    if action.status == .open, let owner = action.ownerID, owner != store.currentPersonID {
                        Button("Send Reminder") { showReminder = true }
                            .buttonStyle(EntryButtonStyle(color: Color(.secondarySystemFill), foreground: .indigo))
                    }
                }
                .padding(.horizontal, 23)
                .padding(.vertical, 8)
                .background(Color(.systemGroupedBackground))
            }
            .sheet(isPresented: $showEdit) { ActionEditor(action: action, defaultOwnerID: nil) }
            .confirmationDialog("Send Reminder", isPresented: $showReminder, titleVisibility: .visible) {
                Button("Send Reminder") { store.recordDemoReminder(for: id) }
            } message: {
                Text("Simulate a reminder to \(action.ownerID.flatMap(store.person)?.name ?? "the owner").")
            }
            .safeAreaInset(edge: .top) {
                if store.remindedActions.contains(id) {
                    Label("Reminder recorded in this demo", systemImage: "checkmark.circle")
                        .font(.footnote).padding(8)
                }
            }
            .alert("Mark this action done?", isPresented: $confirm) {
                Button("Mark Done") { store.toggleAction(id) }
                Button("Cancel", role: .cancel) { confirm = false }
            } message: {
                Text("This action is assigned to someone else.")
            }
        } else {
            ContentUnavailableView("Action unavailable", systemImage: "checklist")
        }
    }
}

#Preview {
    NavigationStack {
        ActionDetailView(id: DemoData.id(32))
            .appDestinations()
    }
    .environment(ManentStore())
}
