import SwiftUI
import UniformTypeIdentifiers
import PhotosUI

struct DemoCaptureView: View {
    @Environment(ManentStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    var onFinish: ((UUID) -> Void)?
    @State private var note = ""
    @State private var showNote = false
    @State private var confirmFinish = false
    @State private var checkMicrophone = false
    @State private var photo: PhotosPickerItem?
    @FocusState private var noteFocused: Bool

    private let waveform: [CGFloat] = [10, 18, 28, 15, 40, 25, 12, 34, 46, 22, 14, 27, 40, 13, 26, 37, 16, 30, 22, 45, 18, 26, 14, 38, 21, 32, 14]

    var body: some View {
        NavigationStack {
            TimelineView(.periodic(from: .now, by: 1)) { context in
                let session = store.capture
                let seconds = session?.duration(at: context.date) ?? 0
                ScrollView {
                    VStack(spacing: 20) {
                        HStack {
                            Text(session?.title ?? "Recording").font(.largeTitle.bold())
                            Spacer()
                            #if DEBUG
                            if session?.issue == nil {
                                debugIssuePicker
                            }
                            #endif
                        }
                        Label(session?.resumedAt == nil ? "Paused" : "Recording", systemImage: "circle.fill")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(session?.resumedAt == nil ? Color.orange : .red)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 6)
                            .background(.red.opacity(0.16), in: Capsule())
                        Text(time(seconds))
                            .font(.system(size: 72, weight: .light).monospacedDigit())
                            .accessibilityLabel("Elapsed time \(time(seconds))")
                        HStack(spacing: 5) {
                            ForEach(waveform.indices, id: \.self) { index in
                                Capsule().fill(.red.opacity(session?.resumedAt == nil ? 0.25 : 0.8))
                                    .frame(width: 4, height: waveform[index])
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .accessibilityHidden(true)
                        VStack(alignment: .leading, spacing: 12) {
                            Toggle("Live transcript", isOn: Binding(
                                get: { store.capture?.transcriptVisible ?? false },
                                set: { store.capture?.transcriptVisible = $0 }
                            ))
                            if session?.transcriptVisible == true {
                                Text("Simulated recording")
                                    .font(.subheadline).foregroundStyle(.secondary)
                            }
                            let markers = session?.markers ?? []
                            let notes = session?.notes ?? []
                            ForEach(markers.indices, id: \.self) { index in
                                Label("Bookmark · \(time(markers[index]))", systemImage: "flag.fill")
                                    .font(.subheadline).foregroundStyle(.orange)
                            }
                            ForEach(notes.indices, id: \.self) { index in
                                Label(notes[index].text, systemImage: "note.text")
                            }
                            if let photoData = session?.photo, let image = UIImage(data: photoData) {
                                Image(uiImage: image).resizable().scaledToFit().frame(maxHeight: 110)
                            }
                        }
                        .padding(20)
                        .frame(minHeight: 180, alignment: .top)
                        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 26))
                        HStack(spacing: 36) {
                            roundButton("Bookmark", icon: "flag.fill", color: Color(.secondarySystemFill)) {
                                store.capture?.markers.append(session?.duration(at: .now) ?? 0)
                            }
                            roundButton(session?.resumedAt == nil ? "Resume" : "Pause", icon: session?.resumedAt == nil ? "play.fill" : "pause.fill",
                                        color: .white, foreground: .black, size: 72) {
                                store.capture?.togglePause(at: .now)
                            }
                            roundButton("Stop", icon: "stop.fill", color: .red) { confirmFinish = true }
                        }
                    }
                    .padding(16)
                }
                .safeAreaInset(edge: .bottom) {
                    if showNote {
                        HStack {
                            Button("Cancel Note", systemImage: "xmark") { note = ""; showNote = false }
                                .labelStyle(.iconOnly)
                            TextField("Note at \(time(seconds))", text: $note).focused($noteFocused)
                            Button("Save Note", systemImage: "checkmark") {
                                store.capture?.notes.append((note.trimmingCharacters(in: .whitespacesAndNewlines), seconds))
                                note = ""
                                showNote = false
                            }
                            .labelStyle(.iconOnly)
                            .disabled(note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                        }
                        .padding(14).background(.regularMaterial)
                    }
                }
            }
            .background {
                LinearGradient(colors: [Color(red: 0.11, green: 0.09, blue: 0.29), .black, .black],
                               startPoint: .top, endPoint: .bottom).ignoresSafeArea()
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Minimize Recording", systemImage: "chevron.left") { dismiss() }
                }
                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button("Add Note", systemImage: "square.and.pencil") {
                        showNote = true
                        noteFocused = true
                    }
                    PhotosPicker(selection: $photo, matching: .images) {
                        Label("Choose Photo", systemImage: "photo")
                    }
                }
            }
            .task(id: photo) {
                if let data = try? await photo?.loadTransferable(type: Data.self), data.count <= 8_000_000 {
                    store.capture?.photo = data
                }
            }
            .alert("Finish Recording?", isPresented: $confirmFinish) {
                Button("Cancel", role: .cancel) { confirmFinish = false }
                Button("Finish") {
                    finish()
                }
            } message: {
                Text("Your recording will be saved on this iPhone.")
            }
        }
        .overlay {
            if let issue = store.capture?.issue, !checkMicrophone {
                RecordingRecoveryView(
                    issue: issue, title: store.capture?.title ?? "Recording",
                    resume: { store.dismissRecordingIssue(resume: $0) },
                    finish: { finish() },
                    keepVoiceNote: { finish(asVoiceNote: true) },
                    delete: { store.discardDemoCapture(); dismiss() },
                    checkMic: { checkMicrophone = true }
                )
            }
        }
        .fullScreenCover(isPresented: $checkMicrophone) {
            NavigationStack {
                VStack(spacing: 18) {
                    Image(systemName: "mic").font(.system(size: 56))
                    Text("Microphone check").font(.largeTitle.bold())
                    Text("Speak normally so Manent can check the microphone.").foregroundStyle(.secondary)
                    ProgressView(value: 0.6)
                    Button("Skip Test") { store.dismissRecordingIssue(); checkMicrophone = false }
                    Button("Continue") { store.dismissRecordingIssue(); checkMicrophone = false }
                        .buttonStyle(.borderedProminent)
                }
                .multilineTextAlignment(.center)
                .padding(28)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Back", systemImage: "chevron.left") { checkMicrophone = false }
                    }
                }
            }
        }
        .preferredColorScheme(.dark)
        .interactiveDismissDisabled()
    }

    #if DEBUG
    private var debugIssuePicker: some View {
        Menu("Simulate recording issue", systemImage: "ladybug") {
            Button("Storage almost full") { store.simulateRecordingIssue(.lowStorage) }
            Button("Low battery") { store.simulateRecordingIssue(.lowBattery) }
            Button("Phone call") { store.simulateRecordingIssue(.phoneCall) }
            Button("Microphone changed") { store.simulateRecordingIssue(.microphoneChanged) }
            Button("No sound") { store.simulateRecordingIssue(.noSound) }
            Button("Very short recording") { store.simulateRecordingIssue(.veryShort) }
            Button("Recovered after close") { store.simulateRecordingIssue(.recoveredAfterClose) }
            Button("Fail minutes on Finish") { store.showDemoProcessingFailure = true; confirmFinish = true }
        }
        .labelStyle(.iconOnly)
    }
    #endif

    private func finish(asVoiceNote: Bool = false) {
        if let id = store.finishActiveDemoCapture(asVoiceNote: asVoiceNote) {
            if !asVoiceNote { onFinish?(id) }
            dismiss()
        }
    }

    private func time(_ seconds: Double) -> String {
        let whole = Int(seconds)
        return String(format: "%02d:%02d", whole / 60, whole % 60)
    }

    private func roundButton(_ label: String, icon: String, color: Color, foreground: Color = .white,
                             size: CGFloat = 56, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon).font(.title2.weight(.semibold))
                .foregroundStyle(foreground)
                .frame(width: size, height: size)
                .background(color, in: Circle())
        }
        .accessibilityLabel(label)
    }
}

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

struct DemoProcessingView: View {
    @Environment(ManentStore.self) private var store
    let job: ProcessingJob

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    Label(job.state == .failed ? "Couldn’t finish the minutes" : "Writing minutes…",
                          systemImage: job.state == .failed ? "exclamationmark.triangle.fill" : "sparkles")
                        .font(.headline)
                    if let failure = job.failureMessage {
                        Text(failure).font(.subheadline)
                    } else {
                        ProgressView(value: job.progress).tint(.indigo)
                        Text("Preparing the demo minutes.").font(.footnote).foregroundStyle(.secondary)
                    }
                }
                .padding(.vertical, 12)
                .listRowBackground(job.state == .failed ? Color.red.opacity(0.09) : Color.indigo.opacity(0.09))
            }
            Section("Progress") {
                Label("Recording saved", systemImage: "checkmark.circle.fill")
                LabeledContent("Transcript", value: job.progress >= 0.4 ? "Done" : "Working")
                LabeledContent("Speakers found", value: job.progress >= 0.6 ? "\(store.speakerTracks.filter { $0.meetingID == job.meetingID }.count) voices" : "Waiting")
                LabeledContent("Minutes, decisions, actions", value: job.state == .failed ? "Failed" : "Working")
            }
            if job.state == .failed {
                Section {
                    Button("Try Again") { store.retryDemoProcessing(for: job.meetingID) }
                        .buttonStyle(EntryButtonStyle(color: .indigo, foreground: .white))
                }
                .listRowBackground(Color.clear)
                NavigationLink("Open Transcript") { MeetingTranscriptView(meetingID: job.meetingID) }
            } else if job.progress >= 0.6 {
                Section("Next") {
                    NavigationLink("Name the last voice") { SpeakerReviewView(meetingID: job.meetingID) }
                }
            }
        }
        .listStyle(.insetGrouped)
        .task(id: job.attempt) {
            guard job.state == .queued || job.state == .running else { return }
            let start = Int(job.progress * 5)
            guard start < 5 else { return }
            for step in (start + 1)...5 {
                do { try await Task.sleep(for: .milliseconds(850)) } catch { return }
                store.updateDemoProcessing(for: job.meetingID, progress: Double(step) / 5)
            }
        }
    }
}
