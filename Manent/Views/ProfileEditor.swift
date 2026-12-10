import PhotosUI
import SwiftUI

struct ProfileEditor: View {
    @Environment(ManentStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State var person: Person
    @State var photo: Data?
    @State private var selectedPhoto: PhotosPickerItem?

    var body: some View {
        Form {
            Section {
                VStack(spacing: 10) {
                    ProfileAvatar(name: person.name, photo: photo)
                    PhotosPicker("Edit Photo", selection: $selectedPhoto, matching: .images)
                }
                .frame(maxWidth: .infinity)
                .listRowBackground(Color.clear)
            }
            Section("Name") {
                Picker("Prefix", selection: optional($person.prefix)) {
                    Text("None").tag("")
                    ForEach(["Dr.", "Mr.", "Ms.", "Mx."], id: \.self) { Text($0) }
                }
                field("Full Name", text: $person.name)
            }
            Section {
                field("Title", text: optional($person.title))
                field("Designation", text: optional($person.designation))
                field("DIN", text: optional($person.directorID))
            } header: {
                Text("Role")
            } footer: {
                Text("DIN appears only on board minutes (SS-1).")
            }
            Section("Contact") {
                field("Email", text: optional($person.email)).keyboardType(.emailAddress)
                field("Phone", text: optional($person.phone)).keyboardType(.phonePad)
            }
            Section {
                VStack(alignment: .leading, spacing: 6) {
                    Text("SHOWN ON MINUTES AS").font(.caption2.bold()).foregroundStyle(.indigo)
                    Text([person.profileDisplayName, person.title].compactMap { $0 }.joined(separator: ", "))
                        .font(.headline)
                }
            }
            .listRowBackground(Color.indigo.opacity(0.12))
        }
        .navigationTitle("Name and Title")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Save", systemImage: "checkmark") {
                    person.name = person.name.trimmingCharacters(in: .whitespacesAndNewlines)
                    store.saveProfile(person, photo: photo)
                    dismiss()
                }
                .buttonStyle(.borderedProminent).tint(.indigo)
                .disabled(person.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
        .task(id: selectedPhoto) {
            if let data = try? await selectedPhoto?.loadTransferable(type: Data.self), data.count <= 8_000_000 {
                photo = data
            }
        }
    }

    private func field(_ title: String, text: Binding<String>) -> some View {
        LabeledContent(title) {
            TextField(title, text: text).multilineTextAlignment(.trailing)
        }
    }

    private func optional(_ value: Binding<String?>) -> Binding<String> {
        Binding(get: { value.wrappedValue ?? "" }, set: { value.wrappedValue = $0.isEmpty ? nil : $0 })
    }
}

#Preview {
    NavigationStack {
        ProfileEditor(person: DemoData.people[0], photo: nil)
            .appDestinations()
    }
    .environment(ManentStore())
}
