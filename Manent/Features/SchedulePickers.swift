import SwiftUI

struct ScheduleDatePicker: View {
    @Environment(\.calendar) private var calendar
    @Binding var start: Date
    @Binding var end: Date

    var body: some View {
        VStack(spacing: 8) {
            DatePicker("Date", selection: Binding(
                get: { start },
                set: { day in
                    let duration = max(60, end.timeIntervalSince(start))
                    let time = calendar.dateComponents([.hour, .minute], from: start)
                    start = calendar.date(bySettingHour: time.hour ?? 9, minute: time.minute ?? 0, second: 0, of: day) ?? day
                    end = start.addingTimeInterval(duration)
                }
            ), displayedComponents: .date)
            .datePickerStyle(.graphical)
            .tint(.indigo)
            HStack {
                DatePicker("Starts", selection: $start, displayedComponents: .hourAndMinute)
                Spacer()
                DatePicker("Ends", selection: $end, displayedComponents: .hourAndMinute)
            }
            .font(.footnote)
        }
        .padding(12)
        .frame(width: 340)
    }
}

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

struct NewDemoPersonView: View {
    @Environment(ManentStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let onSave: (UUID) -> Void
    @State private var name = ""
    @State private var email = ""
    @State private var phone = ""

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    LabeledContent("Name") { TextField("Full name", text: $name) }
                    LabeledContent("Email") {
                        TextField("name@example.com", text: $email)
                            .textContentType(.emailAddress).keyboardType(.emailAddress)
                            .textInputAutocapitalization(.never).autocorrectionDisabled()
                    }
                    LabeledContent("Phone") {
                        TextField("Optional", text: $phone).textContentType(.telephoneNumber).keyboardType(.phonePad)
                    }
                } footer: {
                    Text("Minutes are shared by email.")
                }
            }
            .navigationTitle("New Person")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", systemImage: "xmark") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", systemImage: "checkmark") {
                        if let id = store.addDemoPerson(name: name, email: email, phone: phone.isEmpty ? nil : phone) {
                            onSave(id)
                            dismiss()
                        }
                    }
                    .buttonStyle(.borderedProminent).tint(.indigo)
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ||
                              !ManentStore.validDemoEmail(email.trimmingCharacters(in: .whitespacesAndNewlines)))
                }
            }
        }
        .presentationDragIndicator(.visible)
    }
}
