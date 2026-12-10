import SwiftUI

struct VidurPreview: View {
    @Environment(ManentStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var query = ""
    @State private var question: String?
    @State private var source: EvidenceReference?
    @State private var relatedAction: ActionItem?
    @State private var noEvidence = false

    private let suggestions = ["What did we decide on launch?", "What does Maya owe me?", "Summarize this week"]

    var body: some View {
        NavigationStack {
            List {
                if let question {
                    Section {
                        Text(question)
                            .foregroundStyle(.white)
                            .padding(14)
                            .background(.indigo, in: Capsule())
                            .frame(maxWidth: .infinity, alignment: .trailing)
                            .listRowBackground(Color.clear)
                        VStack(alignment: .leading, spacing: 12) {
                            Label("Vidur", systemImage: "sparkles").font(.headline)
                            if let source {
                                Text("The launch date is pending the Q4 budget review.")
                                Text("Sources").font(.caption).foregroundStyle(.secondary)
                                if store.meeting(source.meetingID) != nil {
                                    NavigationLink(value: AppRoute.meeting(source.meetingID)) {
                                        Label(store.meeting(source.meetingID)?.title ?? "Transcript", systemImage: "waveform")
                                            .foregroundStyle(.indigo)
                                    }
                                }
                            } else if let relatedAction {
                                Text(relatedAction.title)
                            } else if noEvidence {
                                Text("I couldn’t find evidence for this in your meetings.")
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .padding(.vertical, 6)
                    }
                    if let relatedAction {
                        Section("Related Actions") {
                            NavigationLink(relatedAction.title, value: AppRoute.action(relatedAction.id))
                        }
                    }
                } else {
                    Section {
                        Label {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Ask about your meetings").font(.headline)
                                Text("Answers come from this iPhone and link to the moment it was said.")
                                    .font(.footnote).foregroundStyle(.secondary)
                            }
                        } icon: {
                            Image(systemName: "sparkles").foregroundStyle(.indigo)
                        }
                        .padding(.vertical, 8)
                        .listRowBackground(Color.indigo.opacity(0.08))
                    }
                    Section("Suggested") {
                        ForEach(suggestions, id: \.self) { prompt in
                            Button { ask(prompt) } label: { Label(prompt, systemImage: "sparkles") }
                        }
                    }
                    Section("Recent") {
                        Button { ask("Was the budget approved?") } label: {
                            Label("Was the budget approved?", systemImage: "clock")
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Vidur")
            .navigationBarTitleDisplayMode(.inline)
            .appDestinations()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Close", systemImage: "xmark") { dismiss() } }
            }
            .safeAreaInset(edge: .bottom) {
                HStack {
                    Image(systemName: "sparkles").foregroundStyle(.indigo)
                    TextField(question == nil ? "Ask about your meetings" : "Ask a follow-up", text: $query)
                        .submitLabel(.send)
                        .onSubmit { ask(query) }
                }
                .padding(14)
                .background(.regularMaterial, in: Capsule())
                .padding(.horizontal, 24)
                .padding(.vertical, 8)
            }
        }
        .presentationDragIndicator(.visible)
    }

    private func ask(_ text: String) {
        let text = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        question = text
        query = ""
        source = nil
        relatedAction = nil
        let words = text.lowercased().split(whereSeparator: { !$0.isLetter })
        if words.contains("budget") || words.contains("launch") {
            source = store.evidence.first { $0.excerpt.localizedCaseInsensitiveContains("budget") }
        } else if words.contains("maya") {
            relatedAction = store.actions.first { action in
                action.status == .open && action.ownerID.flatMap(store.person)?.name == "Maya Rao"
            }
        }
        noEvidence = source == nil && relatedAction == nil
    }
}

#Preview {
    VidurPreview()
        .environment(ManentStore())
}
