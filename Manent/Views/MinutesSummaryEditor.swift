import AVFoundation
import SwiftUI

struct MinutesSummaryEditor: View {
    @Environment(ManentStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let meetingID: UUID
    @State var text: String

    var body: some View {
        NavigationStack {
            Form { Section("Summary") { TextField("Summary", text: $text, axis: .vertical) } }
                .navigationTitle("Edit Minutes")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button("Cancel", systemImage: "xmark") { dismiss() } }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Save", systemImage: "checkmark") { store.editSummary(for: meetingID, text: text); dismiss() }
                            .buttonStyle(.borderedProminent).tint(.indigo)
                    }
                }
        }
    }
}

#Preview {
    MinutesSummaryEditor(
        meetingID: DemoData.recording.meetingID,
        text: DemoData.draft.sections.first?.body ?? ""
    )
        .environment(ManentStore())
}
