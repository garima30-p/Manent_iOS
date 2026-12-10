import SwiftUI

struct SchedulePeoplePicker: View {
    @Environment(ManentStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @Binding var selection: Set<UUID>
    @State private var draft: Set<UUID> = []
    @State private var query = ""
    @State private var showNewPerson = false

    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack {
                        Image(systemName: "magnifyingglass")
                        TextField("Search Contacts", text: $query)
                    }
                }
                Section {
                    Button("New Person…") { showNewPerson = true }
                }
                Section("Contacts") {
                    ForEach(store.people.filter(matches)) { person in
                        Button {
                            if draft.contains(person.id) { draft.remove(person.id) } else { draft.insert(person.id) }
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(person.name).foregroundStyle(.primary)
                                    if let email = person.email {
                                        Text(email).font(.subheadline).foregroundStyle(.secondary)
                                    }
                                }
                                Spacer()
                                if draft.contains(person.id) {
                                    Image(systemName: "checkmark").foregroundStyle(.primary)
                                }
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(draft.contains(person.id) ? .isSelected : [])
                    }
                }
            }
            .navigationTitle("Add People")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done", systemImage: "checkmark") { selection = draft; dismiss() }
                        .buttonStyle(.borderedProminent).tint(.indigo)
                }
            }
            .sheet(isPresented: $showNewPerson) { NewDemoPersonView { draft.insert($0) } }
        }
        .presentationDragIndicator(.visible)
        .onAppear { draft = selection }
    }

    private func matches(_ person: Person) -> Bool {
        query.isEmpty || person.name.localizedCaseInsensitiveContains(query)
            || person.email?.localizedCaseInsensitiveContains(query) == true
    }
}

#Preview {
    @Previewable @State var selection: Set<UUID> = [DemoData.id(4)]
    SchedulePeoplePicker(selection: $selection)
        .environment(ManentStore())
}
