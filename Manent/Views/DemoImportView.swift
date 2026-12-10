import SwiftUI
import UniformTypeIdentifiers
import PhotosUI

struct DemoImportView: View {
    @Environment(ManentStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let filename: String
    let onFinish: (UUID) -> Void
    @State private var selectedFilename: String
    @State private var title: String
    @State private var recordedAt = DemoData.now
    @State private var seriesID: UUID?
    @State private var showPicker = false

    init(filename: String, onFinish: @escaping (UUID) -> Void) {
        self.filename = filename
        self.onFinish = onFinish
        _selectedFilename = State(initialValue: filename)
        _title = State(initialValue: (filename as NSString).deletingPathExtension)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("File") {
                    HStack {
                        Label(selectedFilename, systemImage: "waveform")
                        Spacer()
                        Button("Replace") { showPicker = true }.buttonStyle(.borderless)
                    }
                }
                Section("Meeting") {
                    TextField("Title", text: $title)
                    DatePicker("Recorded", selection: $recordedAt)
                    Picker("Series", selection: $seriesID) {
                        Text("None").tag(nil as UUID?)
                        ForEach(store.series) { Text($0.title).tag(Optional($0.id)) }
                    }
                }
            }
            .navigationTitle("Import Audio")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel", systemImage: "xmark") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Import", systemImage: "checkmark") {
                        if let id = store.finishDemoCapture(meetingID: nil, title: title, duration: 0, markers: [], captures: [],
                                                            filename: selectedFilename, recordedAt: recordedAt, seriesID: seriesID) {
                            onFinish(id)
                            dismiss()
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .fileImporter(isPresented: $showPicker, allowedContentTypes: [.audio]) { result in
                if case .success(let url) = result {
                    selectedFilename = url.lastPathComponent
                    title = url.deletingPathExtension().lastPathComponent
                }
            }
        }
        .presentationDragIndicator(.visible)
    }
}
#Preview {
    DemoImportView(filename: "test.mp3", onFinish: { id in
        print(id)
    })
    .environment(ManentStore())
}
