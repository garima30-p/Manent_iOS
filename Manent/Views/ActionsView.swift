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

#Preview {
    NavigationStack {
        ActionsView()
            .appDestinations()
    }
    .environment(ManentStore())
}
