import SwiftUI

struct ActionsView: View {
    @Environment(ManentStore.self) private var store
    @State private var filter: Filter = .all
    @State private var showDone = false
    @State private var showNew = false
    @State private var showVidur = false
    @State private var delegated: ActionItem?

    private enum Filter: String, CaseIterable {
        case all = "All"
        case mine = "Assigned to Me"
        case delegated = "Delegated"
    }

    private var visible: [ActionItem] {
        store.actions.filter { action in
            switch filter {
            case .all: true
            case .mine: action.ownerID == store.currentPersonID
            case .delegated: action.assignedByID == store.currentPersonID && action.ownerID != store.currentPersonID
            }
        }
    }

    private var overdue: [ActionItem] {
        visible.filter { $0.isOverdue(at: store.now, calendar: store.calendar) }
    }

    private var today: [ActionItem] {
        visible.filter { action in
            action.status == .open && action.dueAt.map { store.calendar.isDate($0, inSameDayAs: store.now) } == true
        }
    }

    var body: some View {
        List {
            Section {
                HStack(spacing: 16) {
                    let count = visible.filter { $0.status == .done }.count
                    ZStack {
                        Circle().stroke(Color.indigo.opacity(0.16), lineWidth: 7)
                        Circle()
                            .trim(from: 0, to: CGFloat(count) / CGFloat(max(1, visible.count)))
                            .stroke(.indigo, style: StrokeStyle(lineWidth: 7, lineCap: .round))
                            .rotationEffect(.degrees(-90))
                        Text("\(count)/\(visible.count)").font(.caption.weight(.semibold))
                    }
                    .frame(width: 49, height: 49)
                    .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 4) {
                        Text("\(count) of \(visible.count) done").font(.headline)
                        Text("\(overdue.count) overdue · \(today.count) due today")
                            .font(.subheadline).foregroundStyle(.secondary)
                    }
                }
                .padding(.vertical, 8)
            }
            actionSection("Overdue", actions: overdue)
            actionSection("Today", actions: today)
            actionSection("This Week", actions: visible.filter { action in
                action.status == .open && action.dueAt.map {
                    store.calendar.startOfDay(for: $0) > store.calendar.startOfDay(for: store.now)
                } == true
            }.sorted { ($0.dueAt ?? .distantFuture) < ($1.dueAt ?? .distantFuture) })
            actionSection("No Due Date", actions: visible.filter { $0.status == .open && $0.dueAt == nil })
            if showDone { actionSection("Done", actions: visible.filter { $0.status == .done }) }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Actions")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu("Filter", systemImage: "slider.horizontal.3") {
                    Picker("Assignment", selection: $filter) {
                        ForEach(Filter.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                    }
                    Toggle("Show Done", isOn: $showDone)
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button("Vidur", systemImage: "sparkles") { showVidur = true }
            }
            ToolbarItem(placement: .topBarTrailing) { ProfileLink() }
        }
        .overlay(alignment: .bottomTrailing) {
            Button {
                showNew = true
            } label: {
                Image(systemName: "plus").font(.title2.weight(.medium))
                    .foregroundStyle(.white).frame(width: 48, height: 48)
                    .background(Color.indigo.gradient, in: Circle())
            }
            .accessibilityLabel("New Action")
            .padding(14)
        }
        .sheet(isPresented: $showNew) { ActionEditor(action: nil, defaultOwnerID: store.currentPersonID) }
        .sheet(isPresented: $showVidur) { VidurPreview() }
        .alert("Mark this action done?", isPresented: Binding(
            get: { delegated != nil }, set: { if !$0 { delegated = nil } }
        ), presenting: delegated) { action in
            Button("Mark Done") { store.toggleAction(action.id); delegated = nil }
            Button("Cancel", role: .cancel) { delegated = nil }
        } message: { _ in
            Text("This action is assigned to someone else.")
        }
    }

    @ViewBuilder
    private func actionSection(_ title: String, actions: [ActionItem]) -> some View {
        if !actions.isEmpty {
            Section {
                ForEach(actions) { action in
                    HStack(spacing: 18) {
                        Button {
                            if action.status == .open, let owner = action.ownerID, owner != store.currentPersonID {
                                delegated = action
                            } else {
                                store.toggleAction(action.id)
                            }
                        } label: {
                            Image(systemName: action.status == .done ? "checkmark.circle.fill" : "circle")
                                .font(.title3)
                                .foregroundStyle(action.isOverdue(at: store.now, calendar: store.calendar)
                                                 ? Color.red : Color.secondary)
                                .frame(minWidth: 36, minHeight: 44)
                        }
                        .buttonStyle(.borderless)
                        .accessibilityLabel(action.status == .done ? "Reopen \(action.title)" : "Complete \(action.title)")
                        NavigationLink(value: AppRoute.action(action.id)) {
                            HStack {
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(action.title)
                                    let owner = action.ownerID.flatMap(store.person)?.name ?? "Unassigned"
                                    let meeting = action.meetingID.flatMap(store.meeting)?.title
                                    Text([meeting, action.ownerID == store.currentPersonID ? "You" : owner]
                                        .compactMap { $0 }.joined(separator: " · "))
                                        .font(.subheadline).foregroundStyle(.secondary)
                                }
                                Spacer()
                                if let due = action.dueAt {
                                    Text(due, format: .dateTime.weekday(.abbreviated))
                                        .font(.subheadline).foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                }
            } header: {
                Text(title).font(.title3.weight(.semibold))
                    .foregroundStyle(title == "Overdue" ? Color.red : .primary)
                    .textCase(nil)
            }
        }
    }
}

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
