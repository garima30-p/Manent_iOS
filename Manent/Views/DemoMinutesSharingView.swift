import AVFoundation
import SwiftUI

struct DemoMinutesSharingView: View {
    @Environment(ManentStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let meetingID: UUID
    @State private var format = "Minutes · PDF"
    @State private var recipients: Set<UUID> = []
    @State private var added: Set<UUID> = []
    @State private var showSomeone = false
    @State private var confirm = false

    private var attendees: [Person] {
        let ids = Set(store.participants.filter { $0.meetingID == meetingID }.map(\.personID)).union(added)
        return store.people.filter { ids.contains($0.id) && $0.email != nil }
    }

    var body: some View {
        NavigationStack {
            List {
                Picker("Format", selection: $format) {
                    ForEach(["Minutes · PDF", "Formal Minutes · PDF", "Minutes · Text"], id: \.self) { Text($0) }
                }
                Section("Attendees") {
                    ForEach(attendees) { person in
                        Button {
                            if recipients.contains(person.id) { recipients.remove(person.id) } else { recipients.insert(person.id) }
                        } label: {
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(person.name).foregroundStyle(.primary)
                                    Text(person.email ?? "").font(.caption).foregroundStyle(.secondary)
                                }
                                Spacer()
                                if recipients.contains(person.id) { Image(systemName: "checkmark").foregroundStyle(.indigo) }
                            }
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(recipients.contains(person.id) ? .isSelected : [])
                    }
                }
                Button("Add someone", systemImage: "plus") { showSomeone = true }
            }
            .navigationTitle("Send Minutes To")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel", systemImage: "xmark") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Continue", systemImage: "checkmark") { confirm = true }
                        .buttonStyle(.borderedProminent).tint(.indigo).disabled(recipients.isEmpty)
                }
            }
        }
        .onAppear { recipients = Set(attendees.map(\.id)) }
        .sheet(isPresented: $showSomeone) {
            NewDemoPersonView { added.insert($0); recipients.insert($0) }
        }
        .alert("Send Minutes?", isPresented: $confirm) {
            Button("Cancel", role: .cancel) { confirm = false }
            Button("Send") { store.shareDemoMinutes(for: meetingID, recipients: recipients); dismiss() }
        } message: {
            Text("\(format) · \(recipients.count) recipients. Delivery is simulated.")
        }
        .presentationDragIndicator(.visible)
    }
}

#Preview {
    DemoMinutesSharingView(meetingID: DemoData.recording.meetingID)
        .environment(ManentStore())
}
