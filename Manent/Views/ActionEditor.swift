import SwiftUI

struct ActionEditor: View {
    @Environment(ManentStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let actionID: UUID?
    @State private var title: String
    @State private var meetingID: UUID?
    @State private var ownerID: UUID?
    @State private var dueAt: Date?
    @State private var notes: String

    init(action: ActionItem?, defaultOwnerID: UUID?, defaultMeetingID: UUID? = nil) {
        actionID = action?.id
        _title = State(initialValue: action?.title ?? "")
        _meetingID = State(initialValue: action?.meetingID ?? defaultMeetingID)
        _ownerID = State(initialValue: action == nil ? defaultOwnerID : action?.ownerID)
        _dueAt = State(initialValue: action?.dueAt)
        _notes = State(initialValue: action?.notes ?? "")
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Action") { TextField("Action title", text: $title) }
                Section {
                    Picker("Owner", selection: $ownerID) {
                        Text("Unassigned").tag(nil as UUID?)
                        ForEach(store.people) { Text($0.name).tag(Optional($0.id)) }
                    }
                    NavigationLink {
                        Form {
                            DatePicker("Due Date", selection: Binding(
                                get: { dueAt ?? store.now }, set: { dueAt = $0 }
                            ), displayedComponents: .date)
                            Button("Today") { dueAt = store.now }
                            Button("No Due Date") { dueAt = nil }
                        }
                        .navigationTitle("Due")
                    } label: {
                        LabeledContent("Due", value: dueAt?.formatted(date: .abbreviated, time: .omitted) ?? "None")
                    }
                    Picker("Meeting", selection: $meetingID) {
                        Text("None").tag(nil as UUID?)
                        ForEach(store.meetings) { Text($0.title).tag(Optional($0.id)) }
                    }
                }
                Section("Notes") { TextField("Optional", text: $notes, axis: .vertical) }
            }
            .navigationTitle(actionID == nil ? "New Action" : "Edit Action")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", systemImage: "xmark") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", systemImage: "checkmark") {
                        if store.saveAction(id: actionID, title: title, meetingID: meetingID,
                                            ownerID: ownerID, dueAt: dueAt, notes: notes) { dismiss() }
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.indigo)
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
        .presentationDragIndicator(.visible)
    }
}

#Preview {
    ActionEditor(action: nil, defaultOwnerID: DemoData.id(3))
        .environment(ManentStore())
}
