import AVFoundation
import SwiftUI

struct SpeakerReviewView: View {
    @Environment(ManentStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let meetingID: UUID
    var staysOnRecord = false
    @State private var newSpeaker: SpeakerTrack?
    @State private var showMemory = false
    @State private var player = AVSpeechSynthesizer()

    private var speakers: [SpeakerTrack] {
        store.speakerTracks.filter { $0.meetingID == meetingID && !$0.excluded }
    }

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 5) {
                    Text("Who said what?").font(.title.bold())
                    let unnamed = speakers.filter { $0.participantID == nil }.count
                    Text(unnamed == 1 ? "1 voice left." : "\(unnamed) voices left.")
                        .font(.subheadline).foregroundStyle(.secondary)
                }
                .listRowInsets(EdgeInsets(top: 0, leading: 4, bottom: 12, trailing: 4))
                .listRowBackground(Color.clear)
            }
            Section {
                ForEach(speakers) { speaker in
                    let sample = store.transcripts.first { $0.speakerTrackID == speaker.id }
                    HStack(alignment: .top, spacing: 14) {
                        Button("Play sample", systemImage: "play.fill") {
                            if let sample {
                                player.stopSpeaking(at: .immediate)
                                player.speak(AVSpeechUtterance(string: sample.text))
                            }
                        }
                        .labelStyle(.iconOnly)
                        .buttonStyle(.borderless)
                        .frame(width: 44, height: 44)
                        .background(Color.indigo.opacity(0.12), in: Circle())
                        VStack(alignment: .leading, spacing: 9) {
                            if let sample { Text("“" + sample.text + "”").font(.subheadline) }
                            Menu {
                                ForEach(store.people) { person in
                                    Button {
                                        store.assignSpeaker(speaker.id, to: person.id)
                                    } label: {
                                        if store.nameForSpeaker(speaker)?.id == person.id {
                                            Label(person.name, systemImage: "checkmark")
                                        } else {
                                            Text(person.name)
                                        }
                                    }
                                }
                                Button("Someone else…", systemImage: "plus") { newSpeaker = speaker }
                            } label: {
                                HStack {
                                    if let person = store.nameForSpeaker(speaker) {
                                        Text(person.name).fontWeight(.semibold).foregroundStyle(.primary)
                                    } else {
                                        Text("Choose name").fontWeight(.semibold)
                                    }
                                    Spacer()
                                    Image(systemName: "chevron.up.chevron.down").font(.caption)
                                }
                            }
                            .buttonStyle(.borderless)
                        }
                    }
                    .padding(.vertical, 8)
                }
            } header: {
                Text("Voices").font(.headline).foregroundStyle(.primary).textCase(nil)
            }
        }
        .listStyle(.insetGrouped)
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 12) {
                Button("Remember these voices for next time", systemImage: "waveform") { showMemory = true }
                    .font(.subheadline)
                Button("Done") {
                    store.finishSpeakerReview(for: meetingID)
                    if !staysOnRecord { dismiss() }
                }
                .buttonStyle(EntryButtonStyle(color: .indigo, foreground: .white))
            }
            .padding(.horizontal, 23)
            .padding(.vertical, 10)
            .background(Color(.systemGroupedBackground))
        }
        .sheet(item: $newSpeaker) { speaker in
            NewDemoPersonView { store.assignSpeaker(speaker.id, to: $0) }
        }
        .confirmationDialog("Remember Voices?", isPresented: $showMemory, titleVisibility: .visible) {
            Button("Remember Voices") { store.setDemoVoiceMemory(true) }
            Button("Not Now", role: .cancel) { showMemory = false }
        } message: {
            Text("Manent can suggest these names for future meetings. This demo stores your preference only.")
        }
        .onDisappear { player.stopSpeaking(at: .immediate) }
    }
}

#Preview {
    NavigationStack {
        SpeakerReviewView(meetingID: DemoData.speaker.meetingID)
            .appDestinations()
    }
    .environment(ManentStore())
}
