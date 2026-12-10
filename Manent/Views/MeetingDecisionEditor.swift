import AVFoundation
import SwiftUI

struct MeetingDecisionEditor: View {
    @Environment(ManentStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let meetingID: UUID
    @State private var text = ""
    @State private var status = DecisionStatus.agreed

    var body: some View {
        NavigationStack {
            Form {
                TextField("Decision", text: $text, axis: .vertical)
                Picker("Status", selection: $status) {
                    Text("Agreed").tag(DecisionStatus.agreed)
                    Text("Deferred").tag(DecisionStatus.deferred)
                }
            }
            .navigationTitle("Add Decision")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel", systemImage: "xmark") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", systemImage: "checkmark") {
                        store.addMeetingDecision(text, meetingID: meetingID, status: status)
                        dismiss()
                    }
                    .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .buttonStyle(.borderedProminent).tint(.indigo)
                }
            }
        }
    }
}

#Preview {
    MeetingDecisionEditor(meetingID: DemoData.recording.meetingID)
        .environment(ManentStore())
}
