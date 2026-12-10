import SwiftUI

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

#Preview {
    NewDemoPersonView(onSave: { _ in })
        .environment(ManentStore())
}
