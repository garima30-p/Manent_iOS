# Manent source bundle

Exact Swift source for the iOS target after the view-oriented refactor. Paths are relative to the repository root. The root-level domain proposal is outside the target.

## `Manent/App/AppRootView.swift`

```swift
import SwiftUI

struct AppRootView: View {
    @Environment(ManentStore.self) private var store

    var body: some View {
        if store.account != nil {
            MainTabs()
        } else if store.settings.onboardingCompleted {
            WelcomeView()
        } else {
            OnboardingView()
        }
    }
}
```

## `Manent/App/MainTabs.swift`

```swift
import SwiftUI

struct MainTabs: View {
    private enum MainTab: Hashable { case meetings, actions, search }
    @State private var selection = MainTab.meetings
    @State private var meetingsPath: [AppRoute] = []
    @State private var actionsPath: [AppRoute] = []
    @State private var searchPath: [AppRoute] = []

    var body: some View {
        TabView(selection: $selection) {
            Tab("Meetings", systemImage: "calendar", value: MainTab.meetings) {
                NavigationStack(path: $meetingsPath) {
                    MeetingsView(openSearch: { selection = .search }).appDestinations()
                }
            }
            Tab("Actions", systemImage: "checklist", value: MainTab.actions) {
                NavigationStack(path: $actionsPath) {
                    ActionsView().appDestinations()
                }
            }
            Tab(value: MainTab.search, role: .search) {
                NavigationStack(path: $searchPath) {
                    SearchView().appDestinations()
                }
            }
        }
    }
}
```

## `Manent/App/ManentApp.swift`

```swift
import SwiftUI

@main
struct ManentApp: App {
    @State private var store = ManentStore()

    var body: some Scene {
        WindowGroup {
            AppRootView()
                .environment(store)
                .environment(\.timeZone, store.calendar.timeZone)
        }
    }
}
```

## `Manent/Components/DemoEvidencePlayer.swift`

```swift
import AVFoundation
import SwiftUI

struct DemoEvidencePlayer: View {
    @Environment(\.dismiss) private var dismiss
    let evidence: EvidenceReference
    let title: String
    @State private var player = AVSpeechSynthesizer()

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 16) {
                Text(title).font(.headline)
                Text(evidence.excerpt)
                Button("Play sample", systemImage: "play.fill") {
                    player.stopSpeaking(at: .immediate)
                    player.speak(AVSpeechUtterance(string: evidence.excerpt))
                }
                .buttonStyle(.borderedProminent).tint(.indigo)
            }
            .padding(24)
            .navigationTitle("Recording")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Close", systemImage: "xmark") { dismiss() } } }
        }
        .presentationDetents([.medium])
        .onDisappear { player.stopSpeaking(at: .immediate) }
    }
}
```

## `Manent/Components/EmailLayout.swift`

```swift
import SwiftUI

struct EmailLayout<Field: View, Controls: View>: View {
    let title: String
    let subtitle: String
    @ViewBuilder let field: () -> Field
    @ViewBuilder let controls: () -> Controls

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                artwork("EmailSfSymbolEnvelope", width: 60).accessibilityHidden(true)
                Text(title).font(.largeTitle.bold())
                    .accessibilityAddTraits(.isHeader)
                    .padding(.top, 12)
                Text(subtitle)
                    .font(.subheadline).foregroundStyle(.secondary)
                    .frame(minHeight: 40, alignment: .top)
                    .padding(.top, 8)
                field()
                    .padding(.top, 22)
                VStack(spacing: 14, content: controls)
                    .padding(.top, 22)
            }
            .multilineTextAlignment(.center)
            .padding(.horizontal, 16)
            .padding(.top, 4)
            .padding(.bottom, 16)
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(Color(.systemGroupedBackground))
        .navigationBarTitleDisplayMode(.inline)
        .toolbarRole(.editor)
        .tint(indigo)
    }
}

struct EntryField: ViewModifier {
    func body(content: Content) -> some View {
        content.font(.body)
            .multilineTextAlignment(.leading)
            .padding(.horizontal, 16)
            .frame(minHeight: 52)
            .background(Color(.secondarySystemGroupedBackground), in: Capsule())
    }
}
```

## `Manent/Components/EntryArtwork.swift`

```swift
import SwiftUI

func artwork(_ name: String, width: CGFloat) -> some View {
    Image(name).resizable().scaledToFit().frame(width: width)
}
```

## `Manent/Components/EntryButtonStyle.swift`

```swift
import SwiftUI

let indigo = Color(red: 0.30, green: 0.25, blue: 0.88)

struct EntryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled
    let color: Color
    let foreground: Color

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .frame(maxWidth: .infinity, minHeight: 50)
            .foregroundStyle(isEnabled ? foreground : Color(.tertiaryLabel))
            .background(isEnabled ? color : Color(.quaternarySystemFill), in: Capsule())
            .opacity(configuration.isPressed ? 0.78 : 1)
    }
}
```

## `Manent/Components/ProfileAvatar.swift`

```swift
import SwiftUI

struct ProfileAvatar: View {
    let name: String
    let photo: Data?

    var body: some View {
        Group {
            if let photo, let image = UIImage(data: photo) {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                ZStack {
                    Color(red: 0.36, green: 0.34, blue: 0.91)
                    Text(name.split(separator: " ").prefix(2).compactMap(\.first).map(String.init).joined())
                        .font(.largeTitle.weight(.semibold))
                        .foregroundStyle(.white)
                }
            }
        }
        .frame(width: 88, height: 88)
        .clipShape(Circle())
        .accessibilityHidden(true)
    }
}
```

## `Manent/Components/ProfileDisplayName.swift`

```swift
import SwiftUI

extension Person {
    var profileDisplayName: String {
        [prefix, name].compactMap { $0 }.filter { !$0.isEmpty }.joined(separator: " ")
    }
}
```

## `Manent/Components/ProfileLink.swift`

```swift
import SwiftUI

struct ProfileLink: View {
    var body: some View {
        NavigationLink(value: AppRoute.profile) {
            Image("TabsAvatarDefaultIOsPerson").resizable().scaledToFit().frame(width: 32, height: 32)
        }
        .accessibilityLabel("Profile and Settings")
    }
}
```

## `Manent/Components/ScheduleDatePicker.swift`

```swift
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
```

## `Manent/Components/SchedulePeoplePicker.swift`

```swift
import SwiftUI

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
```

## `Manent/MockData/DemoData.swift`

```swift
import Foundation

enum DemoData {
    static let now = Date(timeIntervalSince1970: 1_794_452_700)
    static let zoneID = "Asia/Kolkata"

    static func id(_ number: Int) -> UUID {
        UUID(uuid: (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, UInt8(number)))
    }

    static let workspace = Workspace(
        id: id(1), name: "Personal", kind: .personal,
        organizationID: nil, ownerAccountID: id(2)
    )

    static let settings = AppSettings(
        onboardingCompleted: false, minutesLanguage: "English", rememberVoices: false,
        vidurModel: "Demo", vidurAnswerLength: "Standard", vidurScope: .allMeetings,
        notificationPreferences: [:],
        backup: BackupSettings(enabled: false, includeAudio: false, wifiOnly: true),
        integrations: IntegrationState(microphone: .unknown, calendar: .unknown, contacts: .unknown,
                                       notifications: .unknown, calendarEnabled: false, contactsEnabled: false)
    )

    static let people = [
        Person(id: id(3), workspaceID: id(1), name: "Garima Pant",
               email: "garima@manent.example", title: nil),
        Person(id: id(4), workspaceID: id(1), name: "Maya Rao",
               email: "maya@manent.example", title: nil),
        Person(id: id(5), workspaceID: id(1), name: "Arjun Mehta",
               email: "arjun@manent.example", title: nil),
        Person(id: id(6), workspaceID: id(1), name: "Pawan Joshi", email: nil, title: nil),
        Person(id: id(7), workspaceID: id(1), name: "Aaditya Uniyal", email: nil, title: nil),
        Person(id: id(8), workspaceID: id(1), name: "Dr. Sachin Ghai", email: nil, title: "Chair")
    ]

    static let recurrence = RecurrenceRule(
        frequency: .weekly, interval: 1, weekdays: [], endsAt: nil, timeZoneID: zoneID
    )
    static let series = MeetingSeries(
        id: id(10), workspaceID: id(1), title: "Design review",
        colorToken: "purple", recurrence: recurrence, archived: false
    )

    static let meetings = [
        meeting(11, "Design review", offset: 25 * 60, state: .scheduled, seriesID: id(10)),
        meeting(12, "Studio kickoff", offset: 5 * 3600, state: .scheduled),
        meeting(13, "Finance review", offset: 3 * 86400, state: .scheduled),
        meeting(14, "Finance review", offset: -86400, state: .recordReady, duration: 42),
        meeting(15, "Product planning", offset: -2 * 86400, state: .needsSpeakerReview),
        meeting(16, "Design review", offset: -7 * 86400, state: .recordReady, duration: 38, seriesID: id(10)),
        meeting(17, "October planning", offset: -30 * 86400, state: .recordReady)
    ]

    static let participants = people.dropFirst().enumerated().map { index, person in
        MeetingParticipant(id: id(20 + index), meetingID: id(11), personID: person.id,
                           role: .member, attendance: .expected)
    }

    static let actions = [
        action(31, "Send launch checklist", meeting: 17, owner: 4, due: -3),
        action(32, "Share Q4 budget", meeting: 14, owner: 3, due: 0),
        action(33, "Confirm speaker names", meeting: 15, owner: 3, due: 0),
        action(34, "Update design tokens", meeting: 16, owner: 5, due: 1),
        action(35, "Book October retro", meeting: nil, owner: 5, due: 2)
    ]

    static let decisions = [
        MeetingDecision(id: id(41), meetingID: id(16), text: "Engage the Bengaluru studio at the lower quote",
                        status: .agreed, review: .accepted, evidenceIDs: [], updatedAt: now),
        MeetingDecision(id: id(42), meetingID: id(14), text: "Keep the launch date open pending the Q4 budget",
                        status: .deferred, review: .accepted, evidenceIDs: [id(49)], updatedAt: now)
    ]

    static let minutes = MinutesDocument(id: id(46), meetingID: id(14), currentVersionID: id(47))
    static let draft = MinutesVersion(
        id: id(47), documentID: minutes.id, number: 1, state: .draft,
        sections: [MinutesSection(id: id(48), key: "summary", title: "Summary",
                                  body: "The launch date depends on the Q4 budget review.",
                                  order: 0, evidenceIDs: [id(49)])],
        attendance: [], decisions: [], actions: [], meetingTitle: "Finance review",
        createdAt: now.addingTimeInterval(-86400 + 2520), createdBy: id(3)
    )

    static let evidence = EvidenceReference(
        id: id(49), meetingID: id(14), recordingID: id(43), segmentIDs: [id(45)],
        startSeconds: 730, endSeconds: 738,
        excerpt: "We’ll confirm the launch date after reviewing the Q4 budget."
    )

    static let recording = Recording(
        id: id(43), meetingID: id(14), source: .microphone, durationSeconds: 2520,
        byteCount: 0, recordedAt: now.addingTimeInterval(-86400)
    )
    static let speaker = SpeakerTrack(id: id(44), recordingID: recording.id, meetingID: id(14),
                                      label: "Speaker 1", excluded: false)
    static let transcripts = [
        TranscriptSegment(id: id(45), meetingID: id(14), recordingID: recording.id,
                          speakerTrackID: speaker.id, startSeconds: 730, endSeconds: 738,
                          text: evidence.excerpt,
                          unclear: false, excluded: false)
    ]

    private static func meeting(
        _ key: Int, _ title: String, offset: TimeInterval, state: MeetingState,
        duration: Double = 45, seriesID: UUID? = nil
    ) -> Meeting {
        let start = now.addingTimeInterval(offset)
        let end = start.addingTimeInterval(duration * 60)
        return Meeting(id: id(key), workspaceID: workspace.id, seriesID: seriesID,
                       previousMeetingID: key == 11 ? id(16) : nil, title: title,
                       scheduledStart: start, scheduledEnd: end,
                       actualStart: state == .scheduled ? nil : start,
                       actualEnd: state == .scheduled ? nil : end,
                       timeZoneID: zoneID, recurrence: seriesID == nil ? nil : recurrence,
                       state: state, source: .microphone, createdAt: start.addingTimeInterval(-86400),
                       updatedAt: state == .scheduled ? now : end)
    }

    private static func action(_ key: Int, _ title: String, meeting: Int?, owner: Int, due: Int) -> ActionItem {
        ActionItem(id: id(key), workspaceID: workspace.id, meetingID: meeting.map(id),
                   title: title, ownerID: id(owner), assignedByID: id(3),
                   dueAt: now.addingTimeInterval(Double(due) * 86400), status: .open,
                   evidenceIDs: [], createdAt: now.addingTimeInterval(-4 * 86400), updatedAt: now)
    }
}
```

## `Manent/Models/Actions.swift`

```swift
import Foundation

enum ActionStatus: String, Codable, Sendable {
    case open, done
}

enum AssignmentState: String, Codable, Sendable {
    case pending, confirmed, correctionRequested
}

struct ActionItem: Entity {
    var id: UUID
    var workspaceID: UUID
    var meetingID: UUID?
    var decisionID: UUID?
    var agendaItemID: UUID?
    var title: String
    var ownerID: UUID?
    var assignedByID: UUID
    var dueAt: Date?
    var status: ActionStatus
    var completedAt: Date?
    var completedByID: UUID?
    var notes: String?
    var evidenceIDs: [UUID]
    var createdAt: Date
    var updatedAt: Date
    func isOverdue(at now: Date, calendar: Calendar = .current) -> Bool {
        guard status == .open, let dueAt else { return false }
        return calendar.startOfDay(for: dueAt) < calendar.startOfDay(for: now)
    }
}

struct ActionSuggestion: Entity {
    var id: UUID
    var meetingID: UUID
    var proposedTitle: String
    var proposedOwnerID: UUID?
    var dueAt: Date?
    var agendaItemID: UUID?
    var evidenceIDs: [UUID]
    var review: ReviewState
    var acceptedActionID: UUID?
}

struct AssignmentResponse: Entity {
    var id: UUID
    var actionID: UUID
    var recipientID: UUID
    var shareBatchID: UUID
    var state: AssignmentState
    var message: String?
    var respondedAt: Date?
}
```

## `Manent/Models/Capture.swift`

```swift
import Foundation

enum CaptureSource: String, Codable, Sendable {
    case microphone, importedAudio, notesOnly
}

enum CaptureState: String, Codable, Sendable {
    case preparing, recording, paused, interrupted, finishing, saved, failed
}

enum RecordingIssue: String, Codable, Sendable {
    case phoneCall, microphoneChanged, noSound, lowBattery, lowStorage, veryShort, recoveredAfterClose, unavailable
}

enum JobState: String, Codable, Sendable {
    case queued, running, succeeded, failed, cancelled
}

enum JobStage: String, Codable, Sendable {
    case transcription, speakerIdentification, minutesGeneration
}

struct Recording: Entity {
    var id: UUID
    var meetingID: UUID
    var source: CaptureSource
    var relativeFilePath: String?
    var originalFilename: String?
    var durationSeconds: Double
    var byteCount: Int64
    var recordedAt: Date
    var audioDeletedAt: Date?
}

struct RecordingSession: Entity {
    var id: UUID
    var meetingID: UUID
    var recordingID: UUID
    var state: CaptureState
    var elapsedSeconds: Double
    var transcriptVisible: Bool
    var startedAt: Date
    var lastCheckpointAt: Date?
}

struct RecordingEvent: Entity {
    var id: UUID
    var sessionID: UUID
    var issue: RecordingIssue
    var occurredAt: Date
    var offsetSeconds: Double
    var resolvedAt: Date?
}

struct Bookmark: Entity {
    var id: UUID
    var recordingID: UUID
    var offsetSeconds: Double
    var label: String?
}

struct MeetingNote: Entity {
    var id: UUID
    var meetingID: UUID
    var recordingID: UUID?
    var offsetSeconds: Double?
    var authorID: UUID?
    var text: String
    var createdAt: Date
}

struct Attachment: Entity {
    var id: UUID
    var meetingID: UUID
    var noteID: UUID?
    var recordingID: UUID?
    var offsetSeconds: Double?
    var relativePath: String
    var mimeType: String
    var createdAt: Date
}

struct ProcessingJob: Entity {
    var id: UUID
    var meetingID: UUID
    var recordingID: UUID?
    var stage: JobStage
    var state: JobState
    var progress: Double
    var failureMessage: String?
    var attempt: Int
}

struct SpeakerTrack: Entity {
    var id: UUID
    var recordingID: UUID
    var meetingID: UUID
    var label: String
    var participantID: UUID?
    var excluded: Bool
    var suggestedPersonID: UUID?
    var confidence: Double?
}

struct VoiceMemory: Entity {
    var id: UUID
    var workspaceID: UUID
    var personID: UUID
    var localReference: String
    var consentedAt: Date
    var lastUsedAt: Date?
}

struct TranscriptSegment: Entity {
    var id: UUID
    var meetingID: UUID
    var recordingID: UUID
    var speakerTrackID: UUID
    var startSeconds: Double
    var endSeconds: Double
    var text: String
    var unclear: Bool
    var excluded: Bool
}

struct EvidenceReference: Entity {
    var id: UUID
    var meetingID: UUID
    var recordingID: UUID
    var segmentIDs: [UUID]
    var startSeconds: Double
    var endSeconds: Double
    var excerpt: String
}
```

## `Manent/Models/Identity.swift`

```swift
import Foundation

protocol Entity: Identifiable, Codable, Sendable where ID == UUID {}

enum AccountProvider: String, Codable, Sendable {
    case guest, apple, email
}

enum WorkspaceKind: String, Codable, Sendable {
    case personal, organization
}

struct UserAccount: Entity {
    var id: UUID
    var provider: AccountProvider
    var email: String?
    var deletionRequestedAt: Date?
}

struct UserProfile: Entity {
    var id: UUID
    var accountID: UUID
    var personID: UUID
    var name: String
    var title: String
    var avatarAsset: String?
}

struct Workspace: Entity {
    var id: UUID
    var name: String
    var kind: WorkspaceKind
    var organizationID: UUID?
    var ownerAccountID: UUID
}

struct OrganizationProfile: Entity {
    var id: UUID
    var workspaceID: UUID
    var name: String
    var address: String?
    var logoAsset: String?
    var letterheadText: String?
    var defaultTemplateID: UUID?
}

struct Person: Entity {
    var id: UUID
    var workspaceID: UUID
    var name: String
    var email: String?
    var title: String?
    var avatarAsset: String?
    var colorToken: String?
    var contactIdentifier: String?
    var phone: String?
    var prefix: String?
    var designation: String?
    var directorID: String?
}
```

## `Manent/Models/Meetings.swift`

```swift
import Foundation

enum Attendance: String, Codable, Sendable {
    case expected, present, absent, onLeave
}

enum ParticipantRole: String, Codable, Sendable {
    case chairperson, coordinator, member, invitee, secretary, guest
}

enum RepeatFrequency: String, Codable, Sendable {
    case none, daily, weekly, monthly, yearly, custom
}

enum MeetingState: String, Codable, Sendable {
    case scheduled, recording, processing, needsSpeakerReview, recordReady, cancelled
}

struct RecurrenceRule: Codable, Sendable {
    var frequency: RepeatFrequency
    var interval: Int
    var weekdays: [Int]
    var endsAt: Date?
    var timeZoneID: String
}

struct MeetingSeries: Entity {
    var id: UUID
    var workspaceID: UUID
    var title: String
    var colorToken: String
    var recurrence: RecurrenceRule?
    var archived: Bool
}

struct Meeting: Entity {
    var id: UUID
    var workspaceID: UUID
    var seriesID: UUID?
    var previousMeetingID: UUID?
    var title: String
    var scheduledStart: Date?
    var scheduledEnd: Date?
    var actualStart: Date?
    var actualEnd: Date?
    var timeZoneID: String
    var location: String?
    var coordinatorID: UUID?
    var calendarEventID: String?
    var recurrence: RecurrenceRule?
    var state: MeetingState
    var source: CaptureSource
    var templateID: UUID?
    var createdAt: Date
    var updatedAt: Date
}

struct MeetingParticipant: Entity {
    var id: UUID
    var meetingID: UUID
    var personID: UUID
    var role: ParticipantRole
    var attendance: Attendance
}

struct AgendaItem: Entity {
    var id: UUID
    var meetingID: UUID
    var title: String
    var notes: String?
    var order: Int
}
```

## `Manent/Models/Minutes.swift`

```swift
import Foundation

enum DecisionStatus: String, Codable, Sendable {
    case agreed, deferred, rejected, proposed
}

enum ReviewState: String, Codable, Sendable {
    case suggested, accepted, dismissed
}

enum TemplateKind: String, Codable, Sendable {
    case corporateIndia, boardSS1, generalSS2, projectReview
}

enum VersionState: String, Codable, Sendable {
    case draft, reviewed, signed
}

struct MinutesSection: Entity {
    var id: UUID
    var key: String
    var title: String
    var body: String
    var order: Int
    var evidenceIDs: [UUID]
}

struct TemplateSection: Entity {
    var id: UUID
    var key: String
    var title: String
    var order: Int
    var enabled: Bool
    var wording: String?
}

struct MinutesTemplate: Entity {
    var id: UUID
    var workspaceID: UUID
    var kind: TemplateKind
    var name: String
    var sections: [TemplateSection]
}

struct MinutesDocument: Entity {
    var id: UUID
    var meetingID: UUID
    var currentVersionID: UUID
    var documentNumber: String?
}

struct AttendanceSnapshot: Codable, Sendable {
    var personID: UUID
    var name: String
    var role: ParticipantRole
    var attendance: Attendance
}

struct DecisionSnapshot: Codable, Sendable {
    var decisionID: UUID
    var text: String
    var status: DecisionStatus
    var rationale: String?
    var evidenceIDs: [UUID]
}

struct ActionSnapshot: Codable, Sendable {
    var actionID: UUID
    var title: String
    var ownerName: String?
    var dueAt: Date?
    var status: ActionStatus
}

struct MinutesVersion: Entity {
    var id: UUID
    var documentID: UUID
    var number: Int
    var parentVersionID: UUID?
    var state: VersionState
    var sections: [MinutesSection]
    var attendance: [AttendanceSnapshot]
    var decisions: [DecisionSnapshot]
    var actions: [ActionSnapshot]
    var template: MinutesTemplate?
    var meetingTitle: String
    var organization: OrganizationProfile?
    var createdAt: Date
    var createdBy: UUID
    var amendmentReason: String?
    var signatureID: UUID?
    var frozenAt: Date?
}

struct MeetingDecision: Entity {
    var id: UUID
    var meetingID: UUID
    var agendaItemID: UUID?
    var text: String
    var rationale: String?
    var status: DecisionStatus
    var review: ReviewState
    var decidedByID: UUID?
    var decidedAt: Date?
    var evidenceIDs: [UUID]
    var updatedAt: Date
}
```

## `Manent/Models/Search.swift`

```swift
import Foundation

enum SearchScope: String, Codable, Sendable, CaseIterable {
    case all, meetings, transcripts, actions
}

enum VidurScope: String, Codable, Sendable {
    case allMeetings, thisMeeting, thisMeetingAndSeries
}

enum MessageRole: String, Codable, Sendable {
    case user, assistant
}

struct VidurConversation: Entity {
    var id: UUID
    var workspaceID: UUID
    var scope: VidurScope
    var meetingID: UUID?
    var createdAt: Date
}

struct VidurMessage: Entity {
    var id: UUID
    var conversationID: UUID
    var role: MessageRole
    var text: String
    var evidenceIDs: [UUID]
    var relatedPersonIDs: [UUID]
    var relatedActionIDs: [UUID]
    var createdAt: Date
    var noEvidence: Bool
}

enum SearchTarget: Codable, Sendable {
    case meeting(UUID), transcript(meetingID: UUID, segmentID: UUID), action(UUID)
}

struct SearchResult: Entity {
    var id: UUID
    var target: SearchTarget
    var title: String
    var excerpt: String?
    var evidenceID: UUID?
}
```

## `Manent/Models/Settings.swift`

```swift
import Foundation

enum PermissionState: String, Codable, Sendable {
    case unknown, granted, denied, restricted
}

enum NotificationTarget: Codable, Sendable {
    case meeting(UUID), action(UUID), approval(UUID), delivery(UUID)
}

struct AppNotification: Entity {
    var id: UUID
    var workspaceID: UUID
    var title: String
    var body: String
    var target: NotificationTarget
    var createdAt: Date
    var readAt: Date?
}

struct BackupSettings: Codable, Sendable {
    var enabled: Bool
    var includeAudio: Bool
    var wifiOnly: Bool
    var lastBackupAt: Date?
    var lastBackupBytes: Int64?
}

struct IntegrationState: Codable, Sendable {
    var microphone: PermissionState
    var calendar: PermissionState
    var contacts: PermissionState
    var notifications: PermissionState
    var calendarEnabled: Bool
    var contactsEnabled: Bool
}

struct AppSettings: Codable, Sendable {
    var onboardingCompleted: Bool
    var activeWorkspaceID: UUID?
    var minutesLanguage: String
    var audioRetentionDays: Int?
    var rememberVoices: Bool
    var vidurModel: String
    var vidurAnswerLength: String
    var vidurScope: VidurScope
    var notificationPreferences: [String: Bool]
    var signatureAsset: String?
    var backup: BackupSettings
    var integrations: IntegrationState
}
```

## `Manent/Models/Sharing.swift`

```swift
import Foundation

enum ApprovalState: String, Codable, Sendable {
    case pending, approved, requiresReview, withdrawn
}

enum DeliveryState: String, Codable, Sendable {
    case pending, sent, opened, failed
}

enum DocumentFormat: String, Codable, Sendable {
    case minutesPDF, formalMoMPDF, text
}

struct ApprovalRequest: Entity {
    var id: UUID
    var versionID: UUID
    var approverID: UUID
    var requestedByID: UUID
    var state: ApprovalState
    var requestedAt: Date
    var respondedAt: Date?
    var feedback: String?
}

struct SignatureRecord: Entity {
    var id: UUID
    var versionID: UUID
    var signerID: UUID
    var signerName: String
    var title: String
    var signedAt: Date
    var place: String?
    var signatureAsset: String?
}

struct ShareBatch: Entity {
    var id: UUID
    var versionID: UUID
    var sentByID: UUID
    var format: DocumentFormat
    var createdAt: Date
    var sentAt: Date?
    var correctionOfBatchID: UUID?
}

struct ShareRecipient: Entity {
    var id: UUID
    var batchID: UUID
    var personID: UUID?
    var name: String
    var email: String
    var state: DeliveryState
    var sentAt: Date?
    var openedAt: Date?
    var failureMessage: String?
}

struct CorrectionRecord: Entity {
    var id: UUID
    var meetingID: UUID
    var previousVersionID: UUID
    var revisedVersionID: UUID
    var summary: String
    var shareBatchID: UUID?
}
```

## `Manent/Navigation/AppDestinations.swift`

```swift
import SwiftUI

extension View {
    func appDestinations() -> some View {
        navigationDestination(for: AppRoute.self) { route in
            switch route {
            case .meeting(let id): MeetingDetailView(id: id)
            case .action(let id): ActionDetailView(id: id)
            case .transcript(let meeting, let segment): TranscriptDetailView(meetingID: meeting, segmentID: segment)
            case .profile: ProfileView()
            }
        }
    }
}
```

## `Manent/Navigation/AppRoute.swift`

```swift
import Foundation

enum AppRoute: Hashable {
    case meeting(UUID)
    case action(UUID)
    case transcript(UUID, UUID)
    case profile
}
```

## `Manent/Store/ManentStore.swift`

```swift
import Foundation
import Observation

struct DemoCaptureSession {
    var meetingID: UUID?
    var title: String
    var elapsed: Double = 0
    var resumedAt: Date? = .now
    var transcriptVisible = true
    var markers: [Double] = []
    var notes: [(text: String, offset: Double)] = []
    var photo: Data?
    var issue: RecordingIssue?

    func duration(at date: Date) -> Double {
        elapsed + (resumedAt.map { max(0, date.timeIntervalSince($0)) } ?? 0)
    }

    mutating func togglePause(at date: Date) {
        if resumedAt == nil {
            resumedAt = date
        } else {
            elapsed = duration(at: date)
            resumedAt = nil
        }
    }
}

@MainActor
@Observable
final class ManentStore {
    let now: Date
    let workspace = DemoData.workspace
    let currentPersonID = DemoData.id(3)
    private(set) var settings = DemoData.settings
    private(set) var account: UserAccount?
    private var pendingDemoEmail: String?
    private(set) var meetings = DemoData.meetings
    private(set) var actions = DemoData.actions
    private(set) var remindedActions: Set<UUID> = []
    private(set) var recentQueries = ["budget", "launch date"]
    private(set) var people = DemoData.people
    let series = [DemoData.series]
    private(set) var decisions = DemoData.decisions
    private(set) var transcripts = DemoData.transcripts
    private(set) var recordings = [DemoData.recording]
    private(set) var speakerTracks = [DemoData.speaker]
    private(set) var participants = DemoData.participants
    private(set) var minutesDocuments = [DemoData.minutes]
    private(set) var minutesVersions = [DemoData.draft]
    private(set) var evidence = [DemoData.evidence]
    var capture: DemoCaptureSession?
    private(set) var skipsRecordingNotice = false
    var showDemoProcessingFailure = false
    private var forcedFailureMeetings: Set<UUID> = []
    private var completedSpeakerReviews: Set<UUID> = []
    private(set) var capturePhotos: [UUID: Data] = [:]
    private(set) var jobs: [ProcessingJob] = []
    private(set) var suggestedActions: [UUID: [String]] = [:]
    private(set) var privateMinutes: Set<UUID> = []
    private(set) var sharedRecipients: [UUID: [UUID]] = [:]
    private(set) var notes: [MeetingNote] = []
    private(set) var bookmarks: [Bookmark] = []

    init(now: Date = DemoData.now) {
        self.now = now
    }

    var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: DemoData.zoneID) ?? .gmt
        return calendar
    }

    var upcoming: [Meeting] {
        meetings.filter { $0.state == .scheduled }
            .sorted { ($0.scheduledStart ?? .distantFuture) < ($1.scheduledStart ?? .distantFuture) }
    }

    var recent: [Meeting] {
        meetings.filter { $0.actualStart != nil && $0.state != .cancelled }
            .sorted { ($0.actualStart ?? .distantPast) > ($1.actualStart ?? .distantPast) }
    }

    func completeOnboarding() {
        settings.onboardingCompleted = true
    }

    func enterDemo(provider: AccountProvider, email: String? = nil) {
        settings.activeWorkspaceID = workspace.id
        account = UserAccount(id: workspace.ownerAccountID, provider: provider, email: email)
    }

    static func validDemoEmail(_ email: String) -> Bool {
        let parts = email.split(separator: "@", omittingEmptySubsequences: false)
        guard parts.count == 2, !parts[0].isEmpty, !email.contains(where: \.isWhitespace) else { return false }
        let domain = parts[1].split(separator: ".", omittingEmptySubsequences: false)
        return domain.count >= 2 && domain.allSatisfy { !$0.isEmpty }
    }

    @discardableResult
    func requestDemoCode(email: String) -> Bool {
        guard Self.validDemoEmail(email) else { return false }
        pendingDemoEmail = email
        return true
    }

    func verifyDemoCode(email: String, code: String) -> Bool {
        guard pendingDemoEmail == email, code == "123456" else { return false }
        pendingDemoEmail = nil
        enterDemo(provider: .email, email: email)
        return true
    }

    func signOut() {
        pendingDemoEmail = nil
        account = nil
        settings.activeWorkspaceID = nil
        meetings = DemoData.meetings
        actions = DemoData.actions
        recentQueries = ["budget", "launch date"]
        remindedActions = []
        recordings = [DemoData.recording]
        speakerTracks = [DemoData.speaker]
        transcripts = DemoData.transcripts
        evidence = [DemoData.evidence]
        decisions = DemoData.decisions
        suggestedActions = [:]
        privateMinutes = []
        sharedRecipients = [:]
        minutesDocuments = [DemoData.minutes]
        minutesVersions = [DemoData.draft]
        participants = DemoData.participants
        people = DemoData.people
        profilePhoto = nil
        minutesFormat = "Corporate (India)"
        audioQuality = "High"
        keepsAudio = true
        capture = nil
        skipsRecordingNotice = false
        showDemoProcessingFailure = false
        forcedFailureMeetings = []
        completedSpeakerReviews = []
        capturePhotos = [:]
        jobs = []
        meetingAgendas = [DemoData.id(11): "Launch date\nBudget and Finance estimate\nChecklist owners"]
        notes = []
        bookmarks = []
    }

    func meeting(_ id: UUID) -> Meeting? {
        meetings.first { $0.id == id && $0.workspaceID == workspace.id }
    }

    func action(_ id: UUID) -> ActionItem? {
        actions.first { $0.id == id && $0.workspaceID == workspace.id }
    }

    private(set) var profilePhoto: Data?
    private(set) var minutesFormat = "Corporate (India)"
    private(set) var audioQuality = "High"
    private(set) var keepsAudio = true

    func saveProfile(_ profile: Person, photo: Data?) {
        guard profile.id == currentPersonID, profile.workspaceID == workspace.id,
              let index = people.firstIndex(where: { $0.id == profile.id }) else { return }
        people[index] = profile
        profilePhoto = photo
    }

    func setMinutesFormat(_ format: String) { minutesFormat = format }
    func setAudioQuality(_ quality: String) { audioQuality = quality }
    func setKeepsAudio(_ keep: Bool) { keepsAudio = keep }
    func setMinutesLanguage(_ language: String) { settings.minutesLanguage = language }
    func setCalendarEnabled(_ enabled: Bool) { settings.integrations.calendarEnabled = enabled }
    func setContactsEnabled(_ enabled: Bool) { settings.integrations.contactsEnabled = enabled }
    func setNotificationsEnabled(_ enabled: Bool) { settings.notificationPreferences["enabled"] = enabled }
    func setBackupEnabled(_ enabled: Bool) { settings.backup.enabled = enabled }

    func person(_ id: UUID) -> Person? {
        people.first { $0.id == id && $0.workspaceID == workspace.id }
    }

    func addDemoPerson(name: String, email: String, phone: String? = nil) -> UUID? {
        let name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let email = email.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty, Self.validDemoEmail(email) else { return nil }
        if let person = people.first(where: { $0.email?.caseInsensitiveCompare(email) == .orderedSame }) {
            return person.id
        }
        let person = Person(id: UUID(), workspaceID: workspace.id, name: name, email: email, phone: phone)
        people.append(person)
        return person.id
    }

    func actions(for meetingID: UUID) -> [ActionItem] {
        actions.filter { $0.workspaceID == workspace.id && $0.meetingID == meetingID }
    }

    func currentMinutes(for meetingID: UUID) -> MinutesVersion? {
        guard meeting(meetingID) != nil,
              let document = minutesDocuments.first(where: { $0.meetingID == meetingID }) else { return nil }
        return minutesVersions.first { $0.id == document.currentVersionID && $0.documentID == document.id }
    }

    func recordDemoReminder(for id: UUID) {
        guard let action = action(id), action.status == .open,
              let owner = action.ownerID, owner != currentPersonID else { return }
        remindedActions.insert(id)
    }

    func toggleAction(_ id: UUID) {
        guard let index = actions.firstIndex(where: { $0.id == id && $0.workspaceID == workspace.id }) else { return }
        let complete = actions[index].status == .open
        actions[index].status = complete ? .done : .open
        actions[index].completedAt = complete ? now : nil
        actions[index].completedByID = complete ? currentPersonID : nil
        actions[index].updatedAt = now
    }

    @discardableResult
    func saveAction(id: UUID? = nil, title: String, meetingID: UUID?,
                    ownerID: UUID?, dueAt: Date?, notes: String) -> Bool {
        let title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let notes = notes.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !title.isEmpty, meetingID == nil || meetingID.flatMap(meeting) != nil,
              ownerID == nil || ownerID.flatMap(person) != nil else { return false }
        if let id {
            guard let index = actions.firstIndex(where: { $0.id == id && $0.workspaceID == workspace.id }) else { return false }
            actions[index].title = title
            actions[index].meetingID = meetingID
            actions[index].ownerID = ownerID
            actions[index].dueAt = dueAt
            actions[index].notes = notes.isEmpty ? nil : notes
            actions[index].updatedAt = now
        } else {
            actions.append(ActionItem(id: UUID(), workspaceID: workspace.id, meetingID: meetingID,
                                      title: title, ownerID: ownerID, assignedByID: currentPersonID,
                                      dueAt: dueAt, status: .open, notes: notes.isEmpty ? nil : notes,
                                      evidenceIDs: [], createdAt: now, updatedAt: now))
        }
        return true
    }

    @discardableResult
    func schedule(id: UUID? = nil, title: String, start: Date, end: Date,
                  repeatFrequency: RepeatFrequency = .none, people: Set<UUID> = [],
                  addToCalendar: Bool = false, agenda: String = "", previousMeetingID: UUID? = nil) -> Bool {
        let title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !title.isEmpty, end > start, people.allSatisfy({ person($0) != nil }) else { return false }
        let recurrence = repeatFrequency == .none ? nil : RecurrenceRule(
            frequency: repeatFrequency, interval: 1, weekdays: [], timeZoneID: DemoData.zoneID
        )
        let meetingID = id ?? UUID()
        if let id {
            guard let index = meetings.firstIndex(where: { $0.id == id && $0.state == .scheduled }) else { return false }
            meetings[index].title = title
            meetings[index].scheduledStart = start
            meetings[index].scheduledEnd = end
            meetings[index].recurrence = recurrence
            meetings[index].calendarEventID = addToCalendar ? "demo-\(meetingID)" : nil
            meetings[index].updatedAt = now
        } else {
            meetings.append(Meeting(id: meetingID, workspaceID: workspace.id, previousMeetingID: previousMeetingID, title: title,
                                    scheduledStart: start, scheduledEnd: end, timeZoneID: DemoData.zoneID,
                                    coordinatorID: currentPersonID,
                                    calendarEventID: addToCalendar ? "demo-\(meetingID)" : nil,
                                    recurrence: recurrence, state: .scheduled, source: .microphone,
                                    createdAt: now, updatedAt: now))
        }
        participants.removeAll { $0.meetingID == meetingID && !people.contains($0.personID) }
        for personID in people where !participants.contains(where: { $0.meetingID == meetingID && $0.personID == personID }) {
            participants.append(MeetingParticipant(id: UUID(), meetingID: meetingID, personID: personID,
                                                   role: .member, attendance: .expected))
        }
        meetingAgendas[meetingID] = agenda
        return true
    }

    private(set) var meetingAgendas = [DemoData.id(11): "Launch date\nBudget and Finance estimate\nChecklist owners"]

    func rememberRecordingNoticePreference(_ skip: Bool) {
        skipsRecordingNotice = skip
    }

    #if DEBUG
    func simulateRecordingIssue(_ issue: RecordingIssue, at date: Date = .now) {
        guard capture != nil else { return }
        if issue == .phoneCall, capture?.resumedAt != nil { capture?.togglePause(at: date) }
        if issue == .veryShort {
            capture?.elapsed = 40
            capture?.resumedAt = nil
        }
        if issue == .recoveredAfterClose {
            capture?.elapsed = 32 * 60
            capture?.resumedAt = nil
        }
        capture?.issue = issue
    }
    #endif

    func dismissRecordingIssue(resume: Bool = false, at date: Date = .now) {
        capture?.issue = nil
        if resume, capture?.resumedAt == nil { capture?.togglePause(at: date) }
    }

    func discardDemoCapture() {
        capture = nil
    }

    func beginDemoCapture(meetingID: UUID?, title: String) {
        guard capture == nil else { return }
        capture = DemoCaptureSession(meetingID: meetingID, title: title)
    }

    func finishActiveDemoCapture(asVoiceNote: Bool = false) -> UUID? {
        guard let session = capture,
              let id = finishDemoCapture(meetingID: session.meetingID, title: session.title,
                                         duration: session.duration(at: .now), markers: session.markers,
                                         captures: session.notes, asVoiceNote: asVoiceNote) else { return nil }
        capturePhotos[id] = session.photo
        capture = nil
        return id
    }

    func finishDemoCapture(meetingID: UUID?, title: String, duration: Double, markers: [Double],
                           captures: [(text: String, offset: Double)], filename: String? = nil,
                           recordedAt: Date? = nil, seriesID: UUID? = nil, asVoiceNote: Bool = false) -> UUID? {
        let title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !title.isEmpty, duration >= 0 else { return nil }
        let source: CaptureSource = filename == nil ? .microphone : .importedAudio
        let start = recordedAt ?? now
        let id: UUID
        if let meetingID {
            guard let index = meetings.firstIndex(where: { $0.id == meetingID && $0.state == .scheduled }) else { return nil }
            id = meetingID
            meetings[index].state = asVoiceNote ? .recordReady : .processing
            meetings[index].actualStart = start
            meetings[index].actualEnd = start.addingTimeInterval(duration)
        } else {
            id = UUID()
            meetings.append(Meeting(id: id, workspaceID: workspace.id, seriesID: seriesID, title: title,
                                    actualStart: start, actualEnd: start.addingTimeInterval(duration),
                                    timeZoneID: DemoData.zoneID, state: asVoiceNote ? .recordReady : .processing, source: source,
                                    createdAt: now, updatedAt: now))
        }
        let recording = Recording(id: UUID(), meetingID: id, source: source, originalFilename: filename,
                                  durationSeconds: duration, byteCount: 0, recordedAt: start)
        recordings.append(recording)
        bookmarks.append(contentsOf: markers.map {
            Bookmark(id: UUID(), recordingID: recording.id, offsetSeconds: $0)
        })
        notes.append(contentsOf: captures.map {
            MeetingNote(id: UUID(), meetingID: id, recordingID: recording.id, offsetSeconds: $0.offset,
                        authorID: currentPersonID, text: $0.text, createdAt: now)
        })
        guard !asVoiceNote else { return id }
        if showDemoProcessingFailure {
            forcedFailureMeetings.insert(id)
            showDemoProcessingFailure = false
        }
        jobs.append(ProcessingJob(id: UUID(), meetingID: id, recordingID: recording.id,
                                 stage: .transcription, state: .queued, progress: 0, attempt: 0))
        return id
    }

    func updateDemoProcessing(for meetingID: UUID, progress: Double) {
        guard let index = jobs.firstIndex(where: { $0.meetingID == meetingID }),
              jobs[index].state != .succeeded, jobs[index].state != .failed,
              let meetingIndex = meetings.firstIndex(where: { $0.id == meetingID }) else { return }
        jobs[index].state = .running
        jobs[index].progress = progress
        jobs[index].stage = progress < 0.4 ? .transcription : progress < 0.6 ? .speakerIdentification : .minutesGeneration
        if progress >= 0.6 { prepareDemoTranscript(for: meetingID) }
        guard progress >= 1 else { return }
        if forcedFailureMeetings.remove(meetingID) != nil {
            jobs[index].state = .failed
            jobs[index].failureMessage = "The recording and transcript are safe. Writing stopped because iPhone ran low on memory."
            return
        }
        let section = MinutesSection(id: UUID(), key: "notes", title: "Notes",
                                     body: notes.filter { $0.meetingID == meetingID }.map(\.text).joined(separator: "\n"),
                                     order: 0, evidenceIDs: [])
        let versionID = UUID()
        let documentID = UUID()
        minutesDocuments.append(MinutesDocument(id: documentID, meetingID: meetingID, currentVersionID: versionID))
        let summary = MinutesSection(id: UUID(), key: "summary", title: "Summary",
                                     body: "The team discussed the launch date and the Q4 budget. The launch date stays open until Finance confirms the estimate.",
                                     order: 0, evidenceIDs: evidence.filter { $0.meetingID == meetingID }.map(\.id))
        let sections = section.body.isEmpty ? [summary] : [summary, section]
        minutesVersions.append(MinutesVersion(id: versionID, documentID: documentID, number: 1, state: .draft,
                                              sections: sections, attendance: [],
                                              decisions: [], actions: [], meetingTitle: meetings[meetingIndex].title,
                                              createdAt: now, createdBy: currentPersonID))
        jobs[index].state = .succeeded
        meetings[meetingIndex].state = completedSpeakerReviews.contains(meetingID) ? .recordReady : .needsSpeakerReview
        suggestedActions[meetingID] = ["Send launch checklist to all", "Submit Q4 Finance estimate"]
        addMeetingDecision("The launch date stays open until Finance confirms the Q4 budget.",
                           meetingID: meetingID, status: .deferred, review: .suggested)
    }

    private func prepareDemoTranscript(for meetingID: UUID) {
        guard !speakerTracks.contains(where: { $0.meetingID == meetingID }),
              let recording = recordings.last(where: { $0.meetingID == meetingID }) else { return }
        let lines = ["Let’s launch on 20 November.", "We need a Finance estimate first.", "I can send the estimate by Friday."]
        for (index, line) in lines.enumerated() {
            let personID: UUID? = index < 2 ? DemoData.id(4 + index) : nil
            let participant = personID.map { participantForSpeaker($0, meetingID: meetingID) }
            let speaker = SpeakerTrack(id: UUID(), recordingID: recording.id, meetingID: meetingID,
                                       label: "Speaker \(index + 1)", participantID: participant?.id, excluded: false)
            speakerTracks.append(speaker)
            let step = min(6, recording.durationSeconds / Double(lines.count))
            let start = Double(index) * step
            let segment = TranscriptSegment(id: UUID(), meetingID: meetingID, recordingID: recording.id,
                                            speakerTrackID: speaker.id, startSeconds: start,
                                            endSeconds: min(start + step, recording.durationSeconds),
                                            text: line, unclear: index == 2, excluded: false)
            transcripts.append(segment)
            evidence.append(EvidenceReference(id: UUID(), meetingID: meetingID, recordingID: recording.id,
                                              segmentIDs: [segment.id], startSeconds: segment.startSeconds,
                                              endSeconds: segment.endSeconds, excerpt: line))
        }
    }

    private func participantForSpeaker(_ personID: UUID, meetingID: UUID) -> MeetingParticipant {
        if let index = participants.firstIndex(where: { $0.personID == personID && $0.meetingID == meetingID }) {
            if participants[index].attendance == .expected { participants[index].attendance = .present }
            return participants[index]
        }
        let participant = MeetingParticipant(id: UUID(), meetingID: meetingID, personID: personID,
                                             role: .member, attendance: .present)
        participants.append(participant)
        return participant
    }

    func assignSpeaker(_ speakerID: UUID, to personID: UUID) {
        guard person(personID) != nil,
              let index = speakerTracks.firstIndex(where: { $0.id == speakerID }) else { return }
        let meetingID = speakerTracks[index].meetingID
        speakerTracks[index].participantID = participantForSpeaker(personID, meetingID: meetingID).id
    }

    func nameForSpeaker(_ speaker: SpeakerTrack) -> Person? {
        participants.first(where: { $0.id == speaker.participantID }).flatMap { person($0.personID) }
    }

    func setDemoVoiceMemory(_ enabled: Bool) {
        settings.rememberVoices = enabled
    }

    func finishSpeakerReview(for meetingID: UUID) {
        guard let index = meetings.firstIndex(where: { $0.id == meetingID }),
              meetings[index].state == .processing || meetings[index].state == .needsSpeakerReview else { return }
        completedSpeakerReviews.insert(meetingID)
        if meetings[index].state == .needsSpeakerReview { meetings[index].state = .recordReady }
    }

    func resolveSuggestion(_ title: String, meetingID: UUID, accept: Bool) {
        guard let index = suggestedActions[meetingID]?.firstIndex(of: title) else { return }
        suggestedActions[meetingID]?.remove(at: index)
        if accept {
            let owner = title == "Send launch checklist to all" ? DemoData.id(4) : currentPersonID
            saveAction(title: title, meetingID: meetingID, ownerID: owner,
                       dueAt: calendar.date(byAdding: .day, value: 5, to: now), notes: "")
        }
    }

    func addMeetingDecision(_ title: String, meetingID: UUID, status: DecisionStatus, review: ReviewState = .accepted) {
        let title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !title.isEmpty, meeting(meetingID) != nil else { return }
        decisions.append(MeetingDecision(id: UUID(), meetingID: meetingID, text: title, status: status, review: review,
                                         evidenceIDs: [], updatedAt: now))
    }

    func reviewDecision(_ id: UUID) {
        guard let index = decisions.firstIndex(where: { $0.id == id }) else { return }
        decisions[index].review = .accepted
    }

    func keepMinutesPrivate(for meetingID: UUID) {
        guard meeting(meetingID) != nil else { return }
        privateMinutes.insert(meetingID)
    }

    func shareDemoMinutes(for meetingID: UUID, recipients: Set<UUID>) {
        guard meeting(meetingID) != nil, !recipients.isEmpty,
              recipients.allSatisfy({ person($0)?.email != nil }) else { return }
        sharedRecipients[meetingID] = recipients.sorted { $0.uuidString < $1.uuidString }
        privateMinutes.remove(meetingID)
    }

    func removeDemoMeetingFromLists(_ id: UUID) {
        guard let index = meetings.firstIndex(where: { $0.id == id }) else { return }
        meetings[index].state = .cancelled
    }

    func editSummary(for meetingID: UUID, text: String) {
        guard let version = currentMinutes(for: meetingID),
              let index = minutesVersions.firstIndex(where: { $0.id == version.id }) else { return }
        if let summary = minutesVersions[index].sections.firstIndex(where: { $0.key == "summary" }) {
            minutesVersions[index].sections[summary].body = text
        } else {
            minutesVersions[index].sections.insert(MinutesSection(id: UUID(), key: "summary", title: "Summary",
                                                                  body: text, order: 0, evidenceIDs: []), at: 0)
        }
    }

    func retryDemoProcessing(for meetingID: UUID) {
        guard let index = jobs.firstIndex(where: { $0.meetingID == meetingID && $0.state == .failed }) else { return }
        jobs[index].state = .queued
        jobs[index].progress = 0
        jobs[index].stage = .transcription
        jobs[index].attempt += 1
        jobs[index].failureMessage = nil
    }

    func addRecentQuery(_ value: String) {
        let query = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return }
        recentQueries.removeAll { $0.caseInsensitiveCompare(query) == .orderedSame }
        recentQueries.insert(query, at: 0)
        recentQueries = Array(recentQueries.prefix(5))
    }

    func search(_ value: String) -> [SearchResult] {
        let query = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return [] }
        let matchingMeetings = meetings.filter {
            $0.workspaceID == workspace.id && $0.state != .cancelled && $0.title.localizedCaseInsensitiveContains(query)
        }.map { SearchResult(id: $0.id, target: .meeting($0.id), title: $0.title) }
        let matchingActions = actions.filter {
            $0.workspaceID == workspace.id && $0.title.localizedCaseInsensitiveContains(query)
        }.map { SearchResult(id: $0.id, target: .action($0.id), title: $0.title) }
        let matchingTranscripts = transcripts.filter {
            !$0.excluded && meeting($0.meetingID) != nil && $0.text.localizedCaseInsensitiveContains(query)
        }.map { SearchResult(id: $0.id, target: .transcript(meetingID: $0.meetingID, segmentID: $0.id),
                             title: meeting($0.meetingID)?.title ?? "Transcript", excerpt: $0.text) }
        return matchingMeetings + matchingActions + matchingTranscripts
    }
}
```

## `Manent/Views/ActionDetailView.swift`

```swift
import SwiftUI

struct ActionDetailView: View {
    @Environment(ManentStore.self) private var store
    @State private var confirm = false
    @State private var showEdit = false
    @State private var showReminder = false
    let id: UUID

    var body: some View {
        if let action = store.action(id) {
            List {
                Section {
                    LabeledContent("Owner", value: action.ownerID.flatMap(store.person)?.name ?? "Unassigned")
                    LabeledContent("Due", value: action.dueAt?.formatted(date: .abbreviated, time: .omitted) ?? "No due date")
                    if let meeting = action.meetingID.flatMap(store.meeting) {
                        NavigationLink(value: AppRoute.meeting(meeting.id)) {
                            LabeledContent("Meeting", value: meeting.title)
                        }
                    }
                } header: {
                    VStack(alignment: .leading, spacing: 5) {
                        if action.isOverdue(at: store.now, calendar: store.calendar) {
                            Text("Overdue").font(.subheadline.weight(.medium)).foregroundStyle(.red)
                        }
                        Text(action.title).font(.title.bold()).foregroundStyle(.primary)
                    }
                    .textCase(nil)
                }
                let sources = store.evidence.filter { action.evidenceIDs.contains($0.id) }
                if !sources.isEmpty {
                    Section("Said in the Meeting") {
                        ForEach(sources) { source in
                            if let segment = source.segmentIDs.first {
                                NavigationLink(source.excerpt, value: AppRoute.transcript(source.meetingID, segment))
                            }
                        }
                    }
                }
                Section("Notes") {
                    Button(action.notes ?? "Add a note") { showEdit = true }
                }
            }
            .listStyle(.insetGrouped)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu("More", systemImage: "ellipsis") {
                        Button("Edit Action", systemImage: "pencil") { showEdit = true }
                    }
                }
            }
            .safeAreaInset(edge: .bottom) {
                VStack(spacing: 8) {
                    Button(action.status == .done ? "Reopen Action" : "Mark as Done") {
                        if action.status == .open, let owner = action.ownerID, owner != store.currentPersonID {
                            confirm = true
                        } else {
                            store.toggleAction(id)
                        }
                    }
                    .buttonStyle(EntryButtonStyle(color: .indigo, foreground: .white))
                    if action.status == .open, let owner = action.ownerID, owner != store.currentPersonID {
                        Button("Send Reminder") { showReminder = true }
                            .buttonStyle(EntryButtonStyle(color: Color(.secondarySystemFill), foreground: .indigo))
                    }
                }
                .padding(.horizontal, 23)
                .padding(.vertical, 8)
                .background(Color(.systemGroupedBackground))
            }
            .sheet(isPresented: $showEdit) { ActionEditor(action: action, defaultOwnerID: nil) }
            .confirmationDialog("Send Reminder", isPresented: $showReminder, titleVisibility: .visible) {
                Button("Send Reminder") { store.recordDemoReminder(for: id) }
            } message: {
                Text("Simulate a reminder to \(action.ownerID.flatMap(store.person)?.name ?? "the owner").")
            }
            .safeAreaInset(edge: .top) {
                if store.remindedActions.contains(id) {
                    Label("Reminder recorded in this demo", systemImage: "checkmark.circle")
                        .font(.footnote).padding(8)
                }
            }
            .alert("Mark this action done?", isPresented: $confirm) {
                Button("Mark Done") { store.toggleAction(id) }
                Button("Cancel", role: .cancel) { confirm = false }
            } message: {
                Text("This action is assigned to someone else.")
            }
        } else {
            ContentUnavailableView("Action unavailable", systemImage: "checklist")
        }
    }
}
```

## `Manent/Views/ActionEditor.swift`

```swift
import SwiftUI

struct ActionEditor: View {
    @Environment(ManentStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let actionID: UUID?
    @State private var title: String
    @State private var meetingID: UUID?
    @State private var ownerID: UUID?
    @State private var dueAt: Date?
    @State private var notes: String

    init(action: ActionItem?, defaultOwnerID: UUID?, defaultMeetingID: UUID? = nil) {
        actionID = action?.id
        _title = State(initialValue: action?.title ?? "")
        _meetingID = State(initialValue: action?.meetingID ?? defaultMeetingID)
        _ownerID = State(initialValue: action == nil ? defaultOwnerID : action?.ownerID)
        _dueAt = State(initialValue: action?.dueAt)
        _notes = State(initialValue: action?.notes ?? "")
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Action") { TextField("Action title", text: $title) }
                Section {
                    Picker("Owner", selection: $ownerID) {
                        Text("Unassigned").tag(nil as UUID?)
                        ForEach(store.people) { Text($0.name).tag(Optional($0.id)) }
                    }
                    NavigationLink {
                        Form {
                            DatePicker("Due Date", selection: Binding(
                                get: { dueAt ?? store.now }, set: { dueAt = $0 }
                            ), displayedComponents: .date)
                            Button("Today") { dueAt = store.now }
                            Button("No Due Date") { dueAt = nil }
                        }
                        .navigationTitle("Due")
                    } label: {
                        LabeledContent("Due", value: dueAt?.formatted(date: .abbreviated, time: .omitted) ?? "None")
                    }
                    Picker("Meeting", selection: $meetingID) {
                        Text("None").tag(nil as UUID?)
                        ForEach(store.meetings) { Text($0.title).tag(Optional($0.id)) }
                    }
                }
                Section("Notes") { TextField("Optional", text: $notes, axis: .vertical) }
            }
            .navigationTitle(actionID == nil ? "New Action" : "Edit Action")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", systemImage: "xmark") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", systemImage: "checkmark") {
                        if store.saveAction(id: actionID, title: title, meetingID: meetingID,
                                            ownerID: ownerID, dueAt: dueAt, notes: notes) { dismiss() }
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.indigo)
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
        .presentationDragIndicator(.visible)
    }
}
```

## `Manent/Views/ActionsView.swift`

```swift
import SwiftUI

struct ActionsView: View {
    @Environment(ManentStore.self) private var store
    @State private var filter: Filter = .all
    @State private var showDone = false
    @State private var showNew = false
    @State private var showVidur = false
    @State private var delegated: ActionItem?

    private enum Filter: String, CaseIterable {
        case all = "All"
        case mine = "Assigned to Me"
        case delegated = "Delegated"
    }

    private var visible: [ActionItem] {
        store.actions.filter { action in
            switch filter {
            case .all: true
            case .mine: action.ownerID == store.currentPersonID
            case .delegated: action.assignedByID == store.currentPersonID && action.ownerID != store.currentPersonID
            }
        }
    }

    private var overdue: [ActionItem] {
        visible.filter { $0.isOverdue(at: store.now, calendar: store.calendar) }
    }

    private var today: [ActionItem] {
        visible.filter { action in
            action.status == .open && action.dueAt.map { store.calendar.isDate($0, inSameDayAs: store.now) } == true
        }
    }

    var body: some View {
        List {
            Section {
                HStack(spacing: 16) {
                    let count = visible.filter { $0.status == .done }.count
                    ZStack {
                        Circle().stroke(Color.indigo.opacity(0.16), lineWidth: 7)
                        Circle()
                            .trim(from: 0, to: CGFloat(count) / CGFloat(max(1, visible.count)))
                            .stroke(.indigo, style: StrokeStyle(lineWidth: 7, lineCap: .round))
                            .rotationEffect(.degrees(-90))
                        Text("\(count)/\(visible.count)").font(.caption.weight(.semibold))
                    }
                    .frame(width: 49, height: 49)
                    .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 4) {
                        Text("\(count) of \(visible.count) done").font(.headline)
                        Text("\(overdue.count) overdue · \(today.count) due today")
                            .font(.subheadline).foregroundStyle(.secondary)
                    }
                }
                .padding(.vertical, 8)
            }
            actionSection("Overdue", actions: overdue)
            actionSection("Today", actions: today)
            actionSection("This Week", actions: visible.filter { action in
                action.status == .open && action.dueAt.map {
                    store.calendar.startOfDay(for: $0) > store.calendar.startOfDay(for: store.now)
                } == true
            }.sorted { ($0.dueAt ?? .distantFuture) < ($1.dueAt ?? .distantFuture) })
            actionSection("No Due Date", actions: visible.filter { $0.status == .open && $0.dueAt == nil })
            if showDone { actionSection("Done", actions: visible.filter { $0.status == .done }) }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Actions")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu("Filter", systemImage: "slider.horizontal.3") {
                    Picker("Assignment", selection: $filter) {
                        ForEach(Filter.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                    }
                    Toggle("Show Done", isOn: $showDone)
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button("Vidur", systemImage: "sparkles") { showVidur = true }
            }
            ToolbarItem(placement: .topBarTrailing) { ProfileLink() }
        }
        .overlay(alignment: .bottomTrailing) {
            Button {
                showNew = true
            } label: {
                Image(systemName: "plus").font(.title2.weight(.medium))
                    .foregroundStyle(.white).frame(width: 48, height: 48)
                    .background(Color.indigo.gradient, in: Circle())
            }
            .accessibilityLabel("New Action")
            .padding(14)
        }
        .sheet(isPresented: $showNew) { ActionEditor(action: nil, defaultOwnerID: store.currentPersonID) }
        .sheet(isPresented: $showVidur) { VidurPreview() }
        .alert("Mark this action done?", isPresented: Binding(
            get: { delegated != nil }, set: { if !$0 { delegated = nil } }
        ), presenting: delegated) { action in
            Button("Mark Done") { store.toggleAction(action.id); delegated = nil }
            Button("Cancel", role: .cancel) { delegated = nil }
        } message: { _ in
            Text("This action is assigned to someone else.")
        }
    }

    @ViewBuilder
    private func actionSection(_ title: String, actions: [ActionItem]) -> some View {
        if !actions.isEmpty {
            Section {
                ForEach(actions) { action in
                    HStack(spacing: 18) {
                        Button {
                            if action.status == .open, let owner = action.ownerID, owner != store.currentPersonID {
                                delegated = action
                            } else {
                                store.toggleAction(action.id)
                            }
                        } label: {
                            Image(systemName: action.status == .done ? "checkmark.circle.fill" : "circle")
                                .font(.title3)
                                .foregroundStyle(action.isOverdue(at: store.now, calendar: store.calendar)
                                                 ? Color.red : Color.secondary)
                                .frame(minWidth: 36, minHeight: 44)
                        }
                        .buttonStyle(.borderless)
                        .accessibilityLabel(action.status == .done ? "Reopen \(action.title)" : "Complete \(action.title)")
                        NavigationLink(value: AppRoute.action(action.id)) {
                            HStack {
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(action.title)
                                    let owner = action.ownerID.flatMap(store.person)?.name ?? "Unassigned"
                                    let meeting = action.meetingID.flatMap(store.meeting)?.title
                                    Text([meeting, action.ownerID == store.currentPersonID ? "You" : owner]
                                        .compactMap { $0 }.joined(separator: " · "))
                                        .font(.subheadline).foregroundStyle(.secondary)
                                }
                                Spacer()
                                if let due = action.dueAt {
                                    Text(due, format: .dateTime.weekday(.abbreviated))
                                        .font(.subheadline).foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                }
            } header: {
                Text(title).font(.title3.weight(.semibold))
                    .foregroundStyle(title == "Overdue" ? Color.red : .primary)
                    .textCase(nil)
            }
        }
    }
}
```

## `Manent/Views/AllMeetingsView.swift`

```swift
import SwiftUI

enum MeetingListSection: String, Identifiable, CaseIterable {
    case upcoming = "Upcoming"
    case earlier = "Earlier"
    var id: Self { self }
}

struct AllMeetingsView: View {
    @Environment(ManentStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State var section: MeetingListSection
    let onSearch: () -> Void

    var body: some View {
        NavigationStack {
            List {
                Picker("Meetings", selection: $section) {
                    ForEach(MeetingListSection.allCases) { Text($0.rawValue).tag($0) }
                }
                .pickerStyle(.segmented)
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets())
                Section {
                    ForEach(section == .upcoming ? store.upcoming : store.recent) { meeting in
                        NavigationLink(value: AppRoute.meeting(meeting.id)) {
                            HStack(spacing: 16) {
                                if let date = meeting.scheduledStart ?? meeting.actualStart {
                                    VStack(spacing: 0) {
                                        Text(date.formatted(.dateTime.month(.abbreviated)).uppercased())
                                            .font(.caption2.weight(.semibold)).foregroundStyle(.red)
                                        Text(date.formatted(.dateTime.day())).font(.headline)
                                    }
                                    .frame(width: 38, height: 42)
                                    .background(Color(.secondarySystemFill), in: RoundedRectangle(cornerRadius: 10))
                                }
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(meeting.title)
                                    Text(meeting.recurrence?.frequency == .weekly ? "Repeats weekly" :
                                         "\(store.participants.filter { $0.meetingID == meeting.id }.count) people")
                                        .font(.subheadline).foregroundStyle(.secondary)
                                }
                                Spacer()
                                if let date = meeting.scheduledStart ?? meeting.actualStart {
                                    Text(date, format: .dateTime.hour().minute())
                                        .font(.subheadline).foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("All Meetings")
            .navigationBarTitleDisplayMode(.inline)
            .appDestinations()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Back", systemImage: "chevron.left") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Search", systemImage: "magnifyingglass", action: onSearch)
                }
            }
        }
    }
}
```

## `Manent/Views/DemoCaptureView.swift`

```swift
import SwiftUI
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
```

## `Manent/Views/DemoImportView.swift`

```swift
import SwiftUI
import UniformTypeIdentifiers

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
```

## `Manent/Views/DemoMinutesSharingView.swift`

```swift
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
```

## `Manent/Views/DemoProcessingView.swift`

```swift
import SwiftUI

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
```

## `Manent/Views/EmailEntryView.swift`

```swift
import SwiftUI

struct EmailEntryView: View {
    @Environment(ManentStore.self) private var store
    @State private var email = ""
    @State private var requestedEmail: String?
    @FocusState private var focused: Bool

    private var address: String { email.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        EmailLayout(title: "Continue with Email", subtitle: "We’ll email you a 6-digit code.") {
            TextField("Email address", text: $email)
                .keyboardType(.emailAddress).textContentType(.emailAddress)
                .textInputAutocapitalization(.never).autocorrectionDisabled()
                .focused($focused)
                .submitLabel(.go)
                .onSubmit(sendCode)
                .modifier(EntryField())
        } controls: {
            Button("Send Code", action: sendCode)
                .buttonStyle(EntryButtonStyle(color: indigo, foreground: .white))
                // The Send Code frame has a small leading/trailing inset difference.
                .padding(.leading, 4).padding(.trailing, 12)
                .disabled(!ManentStore.validDemoEmail(address))
        }
        .navigationDestination(item: $requestedEmail) { VerifyEmailView(email: $0) }
        .onAppear { focused = true }
    }

    private func sendCode() {
        guard store.requestDemoCode(email: address) else { return }
        requestedEmail = address
    }
}
```

## `Manent/Views/MeetingDecisionEditor.swift`

```swift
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
```

## `Manent/Views/MeetingDetailView.swift`

```swift
import SwiftUI

struct MeetingDetailView: View {
    @Environment(ManentStore.self) private var store
    let id: UUID
    @State private var showEdit = false
    @State private var showCapture = false
    @State private var showNotice = false
    @State private var startAfterNotice = false
    @State private var showVidur = false

    var body: some View {
        if let meeting = store.meeting(id) {
            if let job = store.jobs.first(where: { $0.meetingID == id && $0.state != .succeeded }) {
                DemoProcessingView(job: job).navigationTitle(meeting.title)
            } else if meeting.state == .scheduled {
                preparation(for: meeting)
            } else if meeting.state == .needsSpeakerReview && store.jobs.contains(where: { $0.meetingID == id }) {
                SpeakerReviewView(meetingID: id, staysOnRecord: true)
            } else {
                MeetingRecordView(meeting: meeting)
            }
        } else {
            ContentUnavailableView("Meeting unavailable", systemImage: "calendar")
        }
    }

    private func preparation(for meeting: Meeting) -> some View {
        let attendees = store.participants.filter { $0.meetingID == id }
        return List {
            Section("Agenda") {
                let items = (store.meetingAgendas[id] ?? "").split(separator: "\n")
                ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                    LabeledContent("\(index + 1)", value: String(item))
                }
                Button("Edit") { showEdit = true }
            }
            if let previous = meeting.previousMeetingID {
                Section("Open From Last Time") {
                    ForEach(store.actions(for: previous).filter { $0.status == .open }) { action in
                        NavigationLink(action.title, value: AppRoute.action(action.id))
                    }
                }
            }
            Section("People") {
                ForEach(attendees) { participant in
                    if let person = store.person(participant.personID) { Text(person.name) }
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle(meeting.title)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Vidur", systemImage: "sparkles") { showVidur = true }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Menu("More", systemImage: "ellipsis") {
                    Button("Edit Meeting", systemImage: "pencil") { showEdit = true }
                }
            }
        }
        .safeAreaInset(edge: .bottom) {
            Button("Start Recording") {
                if store.capture != nil || store.skipsRecordingNotice {
                    startCapture(meeting)
                } else {
                    showNotice = true
                }
            }
                .buttonStyle(EntryButtonStyle(color: .indigo, foreground: .white))
                .padding(.horizontal, 23)
                .padding(.vertical, 8)
        }
        .sheet(isPresented: $showEdit) {
            ScheduleView(meeting: meeting, people: Set(attendees.map(\.personID)), agenda: store.meetingAgendas[id] ?? "")
        }
        .sheet(isPresented: $showVidur) { VidurPreview() }
        .sheet(isPresented: $showNotice, onDismiss: {
            if startAfterNotice { startAfterNotice = false; startCapture(meeting) }
        }) {
            RecordingNoticeView { startAfterNotice = true }
        }
        .fullScreenCover(isPresented: $showCapture) {
            DemoCaptureView()
        }
    }

    private func startCapture(_ meeting: Meeting) {
        store.beginDemoCapture(meetingID: id, title: meeting.title)
        showCapture = true
    }

}
```

## `Manent/Views/MeetingRecordView.swift`

```swift
import SwiftUI

struct MeetingRecordView: View {
    enum Tab: String, CaseIterable {
        case minutes = "Minutes", actions = "Actions", decisions = "Decisions"
    }

    @Environment(ManentStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let meeting: Meeting
    @State private var tab = Tab.minutes
    @State private var showPeople = false
    @State private var showShare = false
    @State private var showPrivate = false
    @State private var showVidur = false
    @State private var showDetails = false
    @State private var showFollowUp = false
    @State private var showTranscript = false
    @State private var showEditor = false
    @State private var showFormal = false
    @State private var showDelete = false
    @State private var showAddAction = false
    @State private var showAddDecision = false
    @State private var playingEvidence: EvidenceReference?

    private var participants: [MeetingParticipant] { store.participants.filter { $0.meetingID == meeting.id } }
    private var actions: [ActionItem] { store.actions(for: meeting.id) }
    private var suggestions: [String] { store.suggestedActions[meeting.id] ?? [] }
    private var decisions: [MeetingDecision] { store.decisions.filter { $0.meetingID == meeting.id } }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                recordHeader
                peopleCard
                if !suggestions.isEmpty || decisions.contains(where: { $0.review == .suggested }) {
                    reviewBanner
                }
                Picker("Record sections", selection: $tab) {
                    Text("Minutes").tag(Tab.minutes)
                    Text("Actions \(actions.count + suggestions.count)").tag(Tab.actions)
                    Text("Decisions \(decisions.count)").tag(Tab.decisions)
                }
                .pickerStyle(.segmented)
                switch tab {
                case .minutes: minutes
                case .actions: actionList
                case .decisions: decisionList
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 8)
        }
        .background(Color(.systemGroupedBackground))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Vidur", systemImage: "sparkles") { showVidur = true }.tint(.indigo)
            }
            ToolbarItemGroup(placement: .topBarTrailing) {
                Button("Share Minutes", systemImage: "square.and.arrow.up") { showShare = true }
                Menu("More", systemImage: "ellipsis") {
                    Button("Meeting Details", systemImage: "info.circle") { showDetails = true }
                    Button("Schedule Follow-Up", systemImage: "calendar") { showFollowUp = true }
                    Button("Show Transcript", systemImage: "doc") { showTranscript = true }
                    Button("Edit Minutes", systemImage: "pencil") { showEditor = true }
                    Button("Formal Minutes (MoM)", systemImage: "doc.on.doc") { showFormal = true }
                    Button("Delete Meeting", systemImage: "trash", role: .destructive) { showDelete = true }
                }
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { sharingFooter }
        .sheet(isPresented: $showPeople) {
            NavigationStack {
                List(participants) { participant in
                    if let person = store.person(participant.personID) {
                        LabeledContent(person.name, value: attendanceLabel(participant.attendance))
                    }
                }
                .navigationTitle("People")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { showPeople = false } } }
            }
        }
        .sheet(isPresented: $showShare) { DemoMinutesSharingView(meetingID: meeting.id) }
        .sheet(isPresented: $showVidur) { VidurPreview() }
        .sheet(isPresented: $showDetails) {
            NavigationStack {
                Form {
                    LabeledContent("Title", value: meeting.title)
                    LabeledContent("Date & Time", value: dateLabel)
                    if let location = meeting.location { LabeledContent("Location", value: location) }
                    LabeledContent("People", value: String(participants.count))
                }
                .navigationTitle("Meeting Details")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { showDetails = false } } }
            }
        }
        .sheet(isPresented: $showFollowUp) {
            ScheduleView(previousMeetingID: meeting.id, suggestedTitle: "Follow-up: " + meeting.title,
                         people: Set(participants.map(\.personID)))
        }
        .sheet(isPresented: $showTranscript) {
            NavigationStack { MeetingTranscriptView(meetingID: meeting.id) }
        }
        .sheet(isPresented: $showEditor) {
            MinutesSummaryEditor(meetingID: meeting.id,
                text: store.currentMinutes(for: meeting.id)?.sections.first(where: { $0.key == "summary" })?.body ?? "")
        }
        .sheet(isPresented: $showFormal) {
            NavigationStack {
                List {
                    Section(meeting.title) { Text(dateLabel) }
                    ForEach(store.currentMinutes(for: meeting.id)?.sections ?? []) { section in
                        Section(section.title) { Text(section.body) }
                    }
                }
                .navigationTitle("Formal Minutes (MoM)")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { showFormal = false } } }
            }
        }
        .sheet(isPresented: $showAddAction) {
            ActionEditor(action: nil, defaultOwnerID: store.currentPersonID, defaultMeetingID: meeting.id)
        }
        .sheet(isPresented: $showAddDecision) {
            MeetingDecisionEditor(meetingID: meeting.id)
        }
        .sheet(item: $playingEvidence) { evidence in
            DemoEvidencePlayer(evidence: evidence, title: meeting.title)
        }
        .alert("Keep Minutes Private?", isPresented: $showPrivate) {
            Button("Cancel", role: .cancel) { showPrivate = false }
            Button("Keep Private") { store.keepMinutesPrivate(for: meeting.id) }
        } message: {
            Text("These minutes stay on this iPhone. No minutes or task notifications will be sent.")
        }
        .alert("Delete Meeting?", isPresented: $showDelete) {
            Button("Cancel", role: .cancel) { showDelete = false }
            Button("Delete Meeting", role: .destructive) { store.removeDemoMeetingFromLists(meeting.id); dismiss() }
        } message: {
            Text("This meeting will be removed from your demo meeting lists.")
        }
    }

    private var recordHeader: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(meeting.title).font(.largeTitle.bold())
            Text(dateLabel).font(.subheadline).foregroundStyle(.secondary)
            HStack {
                if store.currentMinutes(for: meeting.id) != nil {
                    Text("Draft").foregroundStyle(.orange)
                        .padding(.horizontal, 9).padding(.vertical, 5)
                        .background(.orange.opacity(0.13), in: Capsule())
                }
                if let repeatRule = meeting.recurrence, repeatRule.frequency != .none {
                    Text("Repeats " + repeatRule.frequency.rawValue)
                        .foregroundStyle(.indigo)
                        .padding(.horizontal, 10).padding(.vertical, 5)
                        .background(.indigo.opacity(0.12), in: Capsule())
                }
            }
            .font(.caption.weight(.semibold))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 4)
    }

    private var dateLabel: String {
        guard let start = meeting.actualStart ?? meeting.scheduledStart else { return "Meeting record" }
        var label = start.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated).year())
        label += " · " + start.formatted(.dateTime.hour().minute())
        if let end = meeting.actualEnd ?? meeting.scheduledEnd {
            label += " – " + end.formatted(.dateTime.hour().minute())
            label += " · \(max(0, Int(end.timeIntervalSince(start) / 60))) min"
        }
        return label
    }

    private var peopleCard: some View {
        Button {
            showPeople = true
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("People").font(.headline)
                    Text("\(participants.filter { $0.attendance == .present }.count) present · \(participants.filter { $0.attendance == .onLeave }.count) on leave")
                        .font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                ForEach(Array(participants.prefix(4).enumerated()), id: \.element.id) { index, participant in
                    if let person = store.person(participant.personID) {
                        Text(person.name.split(separator: " ").prefix(2).compactMap(\.first).map(String.init).joined())
                            .font(.caption2.weight(.semibold)).foregroundStyle(.white)
                            .frame(width: 28, height: 28)
                            .background([Color.teal, .pink, .green, .orange][index], in: Circle())
                    }
                }
                Image(systemName: "chevron.right").font(.caption.weight(.semibold)).foregroundStyle(.tertiary)
            }
            .padding(16)
            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 26))
        }
        .buttonStyle(.plain)
    }

    private var reviewBanner: some View {
        HStack(spacing: 12) {
            Image(systemName: "sparkles").foregroundStyle(.indigo)
            let pending = decisions.filter { $0.review == .suggested }.count
            Text("\(suggestions.count) actions and \(pending) decisions need your review")
                .font(.subheadline.weight(.semibold))
            Spacer(minLength: 0)
            Button("Review") { tab = suggestions.isEmpty ? .decisions : .actions }
                .buttonStyle(.borderedProminent).tint(.indigo)
        }
        .padding(.horizontal, 15).padding(.vertical, 12)
        .background(.indigo.opacity(0.10), in: RoundedRectangle(cornerRadius: 24))
    }

    private var minutes: some View {
        VStack(alignment: .leading, spacing: 18) {
            let sections = store.currentMinutes(for: meeting.id)?.sections ?? []
            ForEach(sections) { section in
                VStack(alignment: .leading, spacing: 7) {
                    Text(section.title).font(.headline)
                    Text(section.body).font(.subheadline).lineSpacing(3)
                    ForEach(store.evidence.filter { section.evidenceIDs.contains($0.id) }) { evidence in
                        Button("View source", systemImage: "waveform") { playingEvidence = evidence }
                            .font(.footnote).tint(.indigo)
                    }
                }
            }
            if let agenda = store.meetingAgendas[meeting.id], !agenda.isEmpty {
                Text("Agenda").font(.headline)
                ForEach(Array(agenda.split(separator: "\n").enumerated()), id: \.offset) { index, item in
                    Text("\(index + 1). " + item)
                }
            }
            if sections.isEmpty && (store.meetingAgendas[meeting.id] ?? "").isEmpty {
                Text("No minutes were generated for this meeting.").foregroundStyle(.secondary)
            }
        }
        .padding(20).frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 26))
    }

    private var actionList: some View {
        VStack(alignment: .leading, spacing: 10) {
            if !suggestions.isEmpty {
                HStack {
                    Text("Suggested from the meeting").font(.title3.weight(.semibold))
                    Spacer()
                    Text("\(suggestions.count) to review").font(.caption).foregroundStyle(.secondary)
                }
                ForEach(suggestions, id: \.self) { title in
                    VStack(alignment: .leading, spacing: 9) {
                        Text(title).font(.headline)
                        Text(title == "Send launch checklist to all" ? "For the launch checklist" : "For the Q4 budget")
                            .font(.caption).foregroundStyle(.secondary)
                        HStack {
                            Button("Accept") { store.resolveSuggestion(title, meetingID: meeting.id, accept: true) }
                                .buttonStyle(.borderedProminent).tint(.indigo)
                            Button("Dismiss") { store.resolveSuggestion(title, meetingID: meeting.id, accept: false) }
                                .buttonStyle(.bordered).tint(.primary)
                        }
                    }
                    .recordCard()
                }
            }
            HStack {
                Text("Actions").font(.title3.weight(.semibold))
                Spacer()
                Button("Add", systemImage: "plus") { showAddAction = true }
            }
            ForEach(actions) { action in
                NavigationLink(value: AppRoute.action(action.id)) {
                    HStack {
                        Label(action.title, systemImage: action.status == .done ? "checkmark.circle.fill" : "circle")
                        Spacer()
                        Image(systemName: "chevron.right").font(.caption).foregroundStyle(.tertiary)
                    }.recordCard()
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var decisionList: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Decisions").font(.title3.weight(.semibold))
                Text(String(decisions.count)).font(.caption).foregroundStyle(.secondary)
                Spacer()
                Button("Add", systemImage: "plus") { showAddDecision = true }
            }
            ForEach(decisions) { decision in
                NavigationLink {
                    List {
                        Section("Decision") { Text(decision.text).font(.headline) }
                        LabeledContent("Status", value: decision.status.rawValue.capitalized)
                        if let rationale = decision.rationale { Section("Rationale") { Text(rationale) } }
                        if decision.review == .suggested {
                            Button("Mark Reviewed") { store.reviewDecision(decision.id) }
                        }
                    }
                    .navigationTitle("Decision")
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 9) {
                            Text(decision.text).font(.headline)
                            Text(decision.status.rawValue.capitalized)
                                .font(.caption)
                                .foregroundStyle(decision.status == .agreed ? .green : .orange)
                        }
                        Spacer()
                        Image(systemName: "chevron.right").font(.caption).foregroundStyle(.tertiary)
                    }.recordCard()
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var sharingFooter: some View {
        VStack(spacing: 12) {
            Button("Share Minutes") { showShare = true }
                .buttonStyle(EntryButtonStyle(color: .indigo, foreground: .white))
            if store.privateMinutes.contains(meeting.id) {
                Label("Minutes Kept Private", systemImage: "lock").foregroundStyle(.secondary)
            } else if let recipients = store.sharedRecipients[meeting.id] {
                Text("Demo delivery recorded for \(recipients.count) recipients.").foregroundStyle(.secondary)
            } else {
                Button("Continue Without Sharing") { showPrivate = true }.tint(.indigo)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(.regularMaterial)
    }

    private func attendanceLabel(_ attendance: Attendance) -> String {
        attendance == .onLeave ? "On leave" : attendance.rawValue.capitalized
    }
}

private extension View {
    func recordCard() -> some View {
        padding(16).frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 24))
    }
}
```

## `Manent/Views/MeetingTranscriptView.swift`

```swift
import SwiftUI

struct MeetingTranscriptView: View {
    @Environment(ManentStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let meetingID: UUID
    @State private var query = ""
    @State private var unclearOnly = false
    @State private var selection: EvidenceReference?

    var body: some View {
        List {
            ForEach(store.transcripts.filter { line in
                line.meetingID == meetingID && !line.excluded && (!unclearOnly || line.unclear)
                    && (query.isEmpty || line.text.localizedCaseInsensitiveContains(query))
            }) { line in
                let speaker = store.speakerTracks.first { $0.id == line.speakerTrackID }
                Button {
                    selection = store.evidence.first { $0.segmentIDs.contains(line.id) }
                } label: {
                    VStack(alignment: .leading, spacing: 5) {
                        Text(speaker.flatMap(store.nameForSpeaker)?.name ?? speaker?.label ?? "Speaker")
                            .font(.subheadline.weight(.semibold))
                        Text(line.text).foregroundStyle(.primary)
                        if line.unclear {
                            Label("Unclear passage", systemImage: "exclamationmark.triangle")
                                .font(.caption).foregroundStyle(.orange)
                        }
                    }
                }
                .buttonStyle(.plain)
            }
        }
        .navigationTitle("Transcript")
        .navigationBarTitleDisplayMode(.inline)
        .searchable(text: $query, prompt: "Search Transcript")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu("Filter", systemImage: "line.3.horizontal.decrease") {
                    Toggle("Unclear Passages", isOn: $unclearOnly)
                }
            }
        }
        .sheet(item: $selection) { DemoEvidencePlayer(evidence: $0, title: store.meeting(meetingID)?.title ?? "Transcript") }
    }
}
```

## `Manent/Views/MeetingsView.swift`

```swift
import SwiftUI
import UniformTypeIdentifiers

struct MeetingsView: View {
    var openSearch: () -> Void = {}
    @Environment(ManentStore.self) private var store
    @State private var showSchedule = false
    @State private var allMeetings: MeetingListSection?
    @State private var showCapture = false
    @State private var showNotice = false
    @State private var startAfterNotice = false
    @State private var showImportPicker = false
    @State private var importFile: ImportFile?
    @State private var processedMeeting: UUID?
    @State private var showVidur = false

    private struct ImportFile: Identifiable {
        let name: String
        var id: String { name }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                if let next = store.upcoming.first {
                    NavigationLink(value: AppRoute.meeting(next.id)) { hero(next) }
                        .buttonStyle(.plain)
                }
                if !store.upcoming.isEmpty {
                    sectionTitle("Coming Up", section: .upcoming)
                    ScrollView(.horizontal) {
                        HStack(spacing: 10) {
                            ForEach(store.upcoming.dropFirst()) { meeting in
                                NavigationLink(value: AppRoute.meeting(meeting.id)) {
                                    upcomingCard(meeting)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .scrollIndicators(.hidden)
                }
                sectionTitle("Recent", section: .earlier)
                VStack(spacing: 0) {
                    ForEach(store.recent) { meeting in
                        NavigationLink(value: AppRoute.meeting(meeting.id)) { meetingRow(meeting) }
                            .buttonStyle(.plain)
                        if meeting.id != store.recent.last?.id { Divider().padding(.leading, 70) }
                    }
                }
                .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 26))
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 60)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Meetings")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Vidur", systemImage: "sparkles") { showVidur = true }
            }
            ToolbarItem(placement: .topBarTrailing) { ProfileLink() }
        }
        .overlay(alignment: .bottomTrailing) {
            Menu {
                Button("New Recording", systemImage: "mic") {
                    if store.capture != nil || store.skipsRecordingNotice {
                        startCapture()
                    } else {
                        showNotice = true
                    }
                }
                Button("Schedule Meeting", systemImage: "calendar.badge.plus") { showSchedule = true }
                Button("Import Audio", systemImage: "square.and.arrow.down") { showImportPicker = true }
            } label: {
                Image(systemName: "plus").font(.title2.weight(.medium))
                    .foregroundStyle(.white)
                    .frame(width: 48, height: 48)
                    .background(Color.indigo.gradient, in: Circle())
            }
            .accessibilityLabel("Create")
            .padding(14)
        }
        .sheet(isPresented: $showSchedule) { ScheduleView() }
        .sheet(isPresented: $showVidur) { VidurPreview() }
        .fileImporter(isPresented: $showImportPicker, allowedContentTypes: [.audio]) { result in
            if case .success(let url) = result { importFile = ImportFile(name: url.lastPathComponent) }
        }
        .sheet(item: $importFile) { file in
            DemoImportView(filename: file.name) { processedMeeting = $0 }
        }
        .sheet(isPresented: $showNotice, onDismiss: {
            if startAfterNotice { startAfterNotice = false; startCapture() }
        }) {
            RecordingNoticeView { startAfterNotice = true }
        }
        .fullScreenCover(isPresented: $showCapture) {
            DemoCaptureView { processedMeeting = $0 }
        }
        .fullScreenCover(item: $allMeetings) { section in
            AllMeetingsView(section: section, onSearch: { allMeetings = nil; openSearch() })
        }
        .safeAreaInset(edge: .top) {
            if let capture = store.capture {
                Button {
                    showCapture = true
                } label: {
                    Label(capture.resumedAt == nil ? "Resume Recording" : "Recording", systemImage: "waveform")
                        .frame(maxWidth: .infinity)
                        .padding(8)
                }
                .background(.regularMaterial)
            }
        }
        .navigationDestination(item: $processedMeeting) { id in
            MeetingDetailView(id: id)
        }
    }

    private func startCapture() {
        store.beginDemoCapture(meetingID: nil, title: "New Recording")
        showCapture = true
    }

    private func sectionTitle(_ title: String, section: MeetingListSection) -> some View {
        HStack {
            Text(title).font(.title3.weight(.semibold))
            Spacer()
            Button("See All") { allMeetings = section }
        }
        .padding(.horizontal, 16)
    }

    private func hero(_ meeting: Meeting) -> some View {
        let attendees = store.participants.filter { $0.meetingID == meeting.id }.compactMap { store.person($0.personID) }
        return VStack(alignment: .leading, spacing: 6) {
            Text(leadTime(meeting)).font(.caption.weight(.semibold))
            Text(meeting.title).font(.title.bold())
            if let start = meeting.scheduledStart, let end = meeting.scheduledEnd {
                Text("\(start.formatted(.dateTime.hour().minute())) – \(end.formatted(.dateTime.hour().minute()))"
                     + (meeting.recurrence?.frequency == .weekly ? " · Repeats weekly" : ""))
                    .font(.subheadline)
            }
            Spacer(minLength: 12)
            HStack(spacing: 6) {
                if !attendees.isEmpty {
                    HStack(spacing: -5) {
                        ForEach(attendees.prefix(3)) { person in
                            let initials = person.name.split(separator: " ").prefix(2).compactMap(\.first)
                            Text(String(initials)).font(.caption2.bold())
                                .frame(width: 30, height: 30)
                                .background(avatarColor(person), in: Circle())
                        }
                        if attendees.count > 3 {
                            Text("+\(attendees.count - 3)").font(.caption2.bold())
                                .frame(width: 30, height: 30)
                                .background(.gray, in: Circle())
                        }
                    }
                    Text(attendees.prefix(2).map { $0.name.components(separatedBy: " ")[0] }.joined(separator: ", ")
                         + (attendees.count > 2 ? " and \(attendees.count - 2) others" : ""))
                        .font(.caption)
                }
                Spacer()
                Image(systemName: "chevron.right")
            }
        }
        .padding(20)
        .frame(minHeight: 168)
        .foregroundStyle(.white)
        .background {
            RoundedRectangle(cornerRadius: 28).fill(
                LinearGradient(colors: [Color(red: 0.23, green: 0.18, blue: 0.85),
                                        Color(red: 0.44, green: 0.23, blue: 0.94),
                                        Color(red: 0.18, green: 0.48, blue: 0.95)],
                               startPoint: .topLeading, endPoint: .bottom)
            )
            .overlay {
                RoundedRectangle(cornerRadius: 28).fill(
                    RadialGradient(colors: [.pink.opacity(0.52), .clear], center: .trailing,
                                   startRadius: 15, endRadius: 235)
                )
            }
        }
    }

    private func leadTime(_ meeting: Meeting) -> String {
        guard let start = meeting.scheduledStart else { return "UP NEXT" }
        let minutes = Int(start.timeIntervalSince(store.now) / 60)
        return (1...60).contains(minutes) ? "UP NEXT · IN \(minutes) MIN" : "UP NEXT"
    }

    private func avatarColor(_ person: Person) -> Color {
        switch person.id {
        case DemoData.id(4): .orange
        case DemoData.id(5): .green
        default: .cyan
        }
    }

    private func upcomingCard(_ meeting: Meeting) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(meeting.scheduledStart?.formatted(.dateTime.weekday(.abbreviated).day()).uppercased() ?? "")
                .font(.caption.weight(.medium)).foregroundStyle(.red)
            Text(meeting.title).font(.headline)
            Spacer(minLength: 8)
            Text(meeting.scheduledStart?.formatted(.dateTime.hour().minute()) ?? "")
                .font(.subheadline).foregroundStyle(.secondary)
        }
        .padding(16)
        .frame(width: 162, alignment: .leading)
        .frame(minHeight: 124, alignment: .topLeading)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 22))
    }

    private func meetingRow(_ meeting: Meeting) -> some View {
        HStack(spacing: 16) {
            if let date = meeting.actualStart {
                VStack(spacing: 0) {
                    Text(date.formatted(.dateTime.month(.abbreviated)).uppercased())
                        .font(.caption2.weight(.semibold)).foregroundStyle(.red)
                    Text(date.formatted(.dateTime.day())).font(.headline)
                }
                .frame(width: 38, height: 42)
                .background(Color(.secondarySystemFill), in: RoundedRectangle(cornerRadius: 10))
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(meeting.title)
                Text(summary(for: meeting)).font(.subheadline)
                    .foregroundStyle(meeting.state == .needsSpeakerReview ? Color.orange : .secondary)
            }
            Spacer()
            Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(.tertiary)
        }
        .padding(.horizontal, 16)
        .frame(minHeight: 68)
        .contentShape(Rectangle())
    }

    private func summary(for meeting: Meeting) -> String {
        if meeting.state == .needsSpeakerReview { return "Needs speaker review" }
        if store.currentMinutes(for: meeting.id)?.state == .draft { return "Draft minutes" }
        let open = store.actions(for: meeting.id).filter { $0.status == .open }.count
        if open > 0 { return "\(open) open " + (open == 1 ? "action" : "actions") }
        if let start = meeting.actualStart, let end = meeting.actualEnd {
            return "\(Int(end.timeIntervalSince(start) / 60)) min"
        }
        return "Meeting record"
    }
}
```

## `Manent/Views/MinutesSummaryEditor.swift`

```swift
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
```

## `Manent/Views/NewDemoPersonView.swift`

```swift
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
```

## `Manent/Views/OnboardingView.swift`

```swift
import SwiftUI

struct OnboardingView: View {
    @Environment(ManentStore.self) private var store
    @State private var page: Intro = .record

    private enum Intro: Int, CaseIterable {
        case record, minutes, vidur

        var title: String {
            switch self {
            case .record: "Record Every Meeting"
            case .minutes: "Minutes Write Themselves"
            case .vidur: "Ask Vidur Anything"
            }
        }

        var subtitle: String {
            switch self {
            case .record: "One tap captures the whole conversation, even without internet."
            case .minutes: "Decisions, actions and owners, ready the moment you stop."
            case .vidur: "Find what was said or decided."
            }
        }

        var assetPrefix: String { "Intro\(rawValue + 1)" }
    }

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Spacer()
                Button("Skip", action: store.completeOnboarding)
            }
            .padding(.horizontal)
            TabView(selection: $page) {
                ForEach(Intro.allCases, id: \.self) { item in
                    ScrollView {
                        VStack(spacing: 12) {
                            illustration(item)
                            Text(item.title).font(.title.bold())
                            Text(item.subtitle).foregroundStyle(.secondary)
                                .frame(maxWidth: 310)
                        }
                        .multilineTextAlignment(.center)
                        .padding()
                    }
                    .tag(item)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            HStack(spacing: 8) {
                ForEach(Intro.allCases, id: \.self) { item in
                    Capsule().fill(item == page ? indigo : Color.secondary.opacity(0.35))
                        .frame(width: item == page ? 20 : 8, height: 8)
                }
            }
            .accessibilityLabel("Page \(page.rawValue + 1) of 3")
            Button(page == .vidur ? "Get Started" : "Continue") {
                if let next = Intro(rawValue: page.rawValue + 1) {
                    page = next
                } else {
                    store.completeOnboarding()
                }
            }
            .buttonStyle(EntryButtonStyle(color: indigo, foreground: .white))
            .padding()
        }
        .tint(indigo)
        .background(LinearGradient(colors: [indigo.opacity(0.10), Color(.systemBackground)],
                                   startPoint: .top, endPoint: .bottom).ignoresSafeArea())
    }

    private func illustration(_ item: Intro) -> some View {
        ZStack {
            artwork(item.assetPrefix + "AmbientGlow", width: 290)
                .offset(x: -80, y: -75)
            artwork(item.assetPrefix + "AmbientGlow2", width: 260)
                .offset(x: 110, y: 90)
            artwork(item.assetPrefix + "Halo", width: 290)
            artwork(item.assetPrefix + "HaloRing", width: 350)
            switch item {
            case .record:
                Image(systemName: "waveform").font(.system(size: 82, weight: .bold))
                    .foregroundStyle(indigo)
                    .frame(width: 208, height: 145)
                    .background(.background, in: RoundedRectangle(cornerRadius: 32))
            case .minutes:
                Image(systemName: "list.bullet.rectangle.portrait").font(.system(size: 90))
                    .foregroundStyle(indigo)
                    .frame(width: 200, height: 167)
                    .background(.background, in: RoundedRectangle(cornerRadius: 28))
            case .vidur:
                VStack(alignment: .leading, spacing: 16) {
                    Text("Was the budget approved?").font(.headline)
                    Label("Vidur", systemImage: "sparkles").foregroundStyle(indigo)
                    Text("It’s waiting for the Finance estimate.").foregroundStyle(.secondary)
                }
                .padding(20)
                .background(.background, in: RoundedRectangle(cornerRadius: 24))
            }
            if item != .vidur {
                artwork(item.assetPrefix + "Badge", width: 62).offset(x: 95, y: 72)
            }
        }
        .frame(height: 380)
        .frame(maxWidth: .infinity)
        .clipped()
        .accessibilityHidden(true)
    }
}
```

## `Manent/Views/ProfileAccountView.swift`

```swift
import SwiftUI

struct ProfileAccountView: View {
    @Environment(ManentStore.self) private var store
    @State private var confirmSignOut = false

    var body: some View {
        List {
            Section {
                VStack(spacing: 8) {
                    Image("TabsAvatarDefaultIOsPerson")
                        .resizable().scaledToFit()
                        .frame(width: 96, height: 96)
                        .accessibilityHidden(true)
                    Text(store.person(store.currentPersonID)?.profileDisplayName ?? store.workspace.name)
                        .font(.title2.bold())
                    Text(store.account?.email ?? "Guest").font(.subheadline).foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .listRowBackground(Color.clear)
            }
            Section {
                Button("Sign Out", role: .destructive) { confirmSignOut = true }
            }
        }
        .navigationTitle("Account")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Sign Out?", isPresented: $confirmSignOut) {
            Button("Cancel", role: .cancel) { confirmSignOut = false }
            Button("Sign Out", role: .destructive) { store.signOut() }
        } message: {
            Text("Signing out resets this demo session.")
        }
    }
}
```

## `Manent/Views/ProfileEditor.swift`

```swift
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
```

## `Manent/Views/ProfileView.swift`

```swift
import SwiftUI

struct ProfileView: View {
    @Environment(ManentStore.self) private var store
    @State private var editProfile = false
    @State private var openAccount = false

    private var person: Person? { store.person(store.currentPersonID) }

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                identity
                statistics
                group("You") {
                    Button { editProfile = true } label: {
                        row("Name and Title", icon: "person.fill", color: .indigo, value: person?.title)
                    }
                    separator
                    pending("Signature", icon: "rectangle.and.pencil.and.ellipsis", color: .indigo,
                            value: store.settings.signatureAsset == nil ? nil : "Added")
                }
                group("Organization and Minutes") {
                    NavigationLink {
                        Form { LabeledContent("Organization", value: store.workspace.name) }
                            .navigationTitle("Organization")
                            .navigationBarTitleDisplayMode(.inline)
                    } label: {
                        row("Organization", icon: "briefcase", color: .cyan, value: store.workspace.name)
                    }
                    separator
                    pending("Letterhead and Logo", icon: "text.page", color: .indigo)
                    separator
                    choice("Format", icon: "list.dash", color: .orange, value: store.minutesFormat,
                           values: ["Corporate (India)", "Board Minutes (SS-1)", "General Minutes"], save: store.setMinutesFormat)
                    separator
                    NavigationLink {
                        List(["English", "English (India)", "Hindi"], id: \.self) { language in
                            Button {
                                store.setMinutesLanguage(language)
                            } label: {
                                HStack {
                                    Text(language)
                                    Spacer()
                                    if store.settings.minutesLanguage == language { Image(systemName: "checkmark") }
                                }
                            }
                        }
                        .navigationTitle("Language")
                        .navigationBarTitleDisplayMode(.inline)
                    } label: {
                        row("Language", icon: "globe", color: .blue, value: store.settings.minutesLanguage)
                    }
                    separator
                    pending("Minutes Studio", icon: "richtext.page", color: .pink)
                }
                audioSettings
                group("Vidur") {
                    pending("Vidur", icon: "sparkles", color: .indigo)
                    separator
                    toggle("Name Speakers After Each Meeting", icon: "person.2.fill", color: .indigo,
                           value: { store.settings.rememberVoices }, save: store.setDemoVoiceMemory)
                }
                group("Integrations") {
                    setting("Apple Calendar", icon: "calendar", color: .red,
                            value: { store.settings.integrations.calendarEnabled }, save: store.setCalendarEnabled)
                    separator
                    setting("Contacts", icon: "person.fill", color: .orange,
                            value: { store.settings.integrations.contactsEnabled }, save: store.setContactsEnabled)
                    separator
                    setting("Notifications", icon: "bell.fill", color: .red,
                            value: { store.settings.notificationPreferences["enabled"] ?? false }, save: store.setNotificationsEnabled)
                }
                group("Privacy and Data") {
                    pending("Lock with Face ID", icon: "lock.fill", color: .indigo)
                    separator
                    setting("iCloud Backup", icon: "icloud", color: .blue,
                            value: { store.settings.backup.enabled }, save: store.setBackupEnabled)
                    separator
                    pending("Export All Minutes", icon: "square.and.arrow.up", color: .indigo)
                    separator
                    pending("Delete All Data", icon: "trash.fill", color: .red)
                }
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 16)
            .padding(.bottom, 16)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Profile")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Edit Profile", systemImage: "square.and.pencil") { editProfile = true }
            }
        }
        .navigationDestination(isPresented: $editProfile) {
            if let person { ProfileEditor(person: person, photo: store.profilePhoto) }
        }
        .navigationDestination(isPresented: $openAccount) { ProfileAccountView() }
    }

    private var identity: some View {
        VStack(spacing: 3) {
            Button {
                openAccount = true
            } label: {
                ProfileAvatar(name: person?.name ?? store.workspace.name, photo: store.profilePhoto)
                    .overlay(alignment: .bottomTrailing) {
                        Image(systemName: "camera.fill")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.indigo)
                            .frame(width: 30, height: 30)
                            .background(Color(.secondarySystemGroupedBackground), in: Circle())
                            .offset(x: 7, y: 2)
                    }
            }
            .accessibilityLabel("Profile photo and account")
            .padding(.bottom, 9)
            Text(person?.profileDisplayName ?? store.workspace.name)
                .font(.title.bold())
            Text([person?.title, store.workspace.name].compactMap { $0 }.joined(separator: " · "))
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .multilineTextAlignment(.center)
        .padding(.top, 4)
    }

    private var statistics: some View {
        HStack(spacing: 8) {
            let count = store.meetings.filter { $0.state != .cancelled }.count
            let time = store.recordings.reduce(0) { $0 + $1.durationSeconds }
            stat(count.formatted(), title: "Meetings", color: .indigo)
            stat(Duration.seconds(time).formatted(.units(allowed: [.hours, .minutes], width: .abbreviated)), title: "Recorded", color: .indigo)
            stat(store.actions.filter { $0.status == .open }.count.formatted(), title: "Open actions", color: .orange)
        }
    }

    private var audioSettings: some View {
        group("Audio") {
            NavigationLink {
                List(store.recordings) { recording in
                    LabeledContent(store.meeting(recording.meetingID)?.title ?? "Recording",
                                   value: Duration.seconds(recording.durationSeconds).formatted(.units(allowed: [.hours, .minutes, .seconds], width: .abbreviated)))
                }
                .navigationTitle("Recordings on This iPhone")
                .navigationBarTitleDisplayMode(.inline)
            } label: {
                row("Recordings on This iPhone", icon: "waveform", color: .indigo,
                    value: ByteCountFormatter.string(fromByteCount: store.recordings.reduce(0) { $0 + $1.byteCount }, countStyle: .file))
            }
            separator
            choice("Audio Quality", icon: "speaker.wave.2", color: .orange, value: store.audioQuality,
                   values: ["Standard", "High"], save: store.setAudioQuality)
            separator
            toggle("Keep Audio After Minutes", icon: "lock.fill", color: .indigo,
                   value: { store.keepsAudio }, save: store.setKeepsAudio)
            separator
            pending("Test Microphone", icon: "microphone.fill", color: .red)
        }
    }

    private func stat(_ number: String, title: String, color: Color) -> some View {
        VStack(spacing: 3) {
            Text(number).font(.title2.bold()).foregroundStyle(color)
            Text(title).font(.caption2).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, minHeight: 72)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20))
        .accessibilityElement(children: .combine)
    }

    private func group<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title.uppercased())
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.leading, 16)
                .accessibilityAddTraits(.isHeader)
            VStack(spacing: 0, content: content)
                .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 26))
        }
    }

    private var separator: some View { Divider().padding(.leading, 72).padding(.trailing, 16) }

    private func badge(_ icon: String, color: Color) -> some View {
        Image(systemName: icon)
            .font(.system(size: 15, weight: .medium))
            .foregroundStyle(.white)
            .frame(width: 30, height: 30)
            .background(color, in: RoundedRectangle(cornerRadius: 8))
            .accessibilityHidden(true)
    }

    private func row(_ title: String, icon: String, color: Color, value: String? = nil,
                     indicator: String = "chevron.right") -> some View {
        HStack(spacing: 0) {
            badge(icon, color: color).padding(.trailing, 28)
            Text(title).foregroundStyle(.primary)
            Spacer(minLength: 6)
            if let value, !value.isEmpty {
                Text(value).foregroundStyle(.secondary).lineLimit(1).padding(.trailing, 10)
            }
            Image(systemName: indicator).font(.footnote.weight(.medium)).foregroundStyle(.tertiary)
        }
        .padding(.horizontal, 14)
        .frame(minHeight: 52)
        .contentShape(Rectangle())
    }

    private func pending(_ title: String, icon: String, color: Color, value: String? = nil) -> some View {
        row(title, icon: icon, color: color, value: value)
            .accessibilityHint("Unavailable in this demo")
    }

    private func choice(_ title: String, icon: String, color: Color, value: String, values: [String],
                        save: @escaping (String) -> Void) -> some View {
        Menu {
            ForEach(values, id: \.self) { option in
                Button {
                    save(option)
                } label: {
                    if option == value { Label(option, systemImage: "checkmark") } else { Text(option) }
                }
            }
        } label: {
            row(title, icon: icon, color: color, value: value, indicator: "chevron.up.chevron.down")
        }
    }

    private func toggle(_ title: String, icon: String, color: Color, value: @escaping @MainActor () -> Bool,
                        save: @escaping (Bool) -> Void) -> some View {
        Toggle(isOn: Binding(get: { value() }, set: { save($0) })) {
            HStack(spacing: 28) {
                badge(icon, color: color)
                Text(title)
            }
        }
        .padding(.horizontal, 14)
        .frame(minHeight: 52)
    }

    private func setting(_ title: String, icon: String, color: Color, value: @escaping @MainActor () -> Bool,
                         save: @escaping (Bool) -> Void) -> some View {
        NavigationLink {
            Form {
                Toggle(title, isOn: Binding(get: { value() }, set: { save($0) }))
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
        } label: {
            row(title, icon: icon, color: color, value: value() ? "On" : "Off")
        }
    }
}
```

## `Manent/Views/RecordingNoticeView.swift`

```swift
import AVFoundation
import SwiftUI

struct RecordingNoticeView: View {
    @Environment(ManentStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let onStart: () -> Void
    @State private var playNotice = true
    @State private var skipNextTime = false
    @State private var startRequested = false

    private static let speaker = AVSpeechSynthesizer()
    private static let notice = "This meeting is being recorded and transcribed on this iPhone."

    var body: some View {
        ScrollView {
            VStack(spacing: 8) {
                Image(systemName: "mic.fill").font(.largeTitle).foregroundStyle(.indigo)
                Text("Let Everyone Know").font(.title2.bold())
                Text("People should know they’re being recorded. Manent can say it for you, or you can tell them yourself.")
                    .font(.subheadline).foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 14)
                VStack(spacing: 0) {
                    choice("Play a Short Notice", detail: "“" + Self.notice + "”", play: true)
                    choice("I’ve Told Everyone", detail: "Nothing is played.", play: false)
                    Toggle("Don’t Ask Again", isOn: $skipNextTime).padding(16)
                }
                .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 26))
                Button("Start Recording") {
                    guard !startRequested else { return }
                    startRequested = true
                    store.rememberRecordingNoticePreference(skipNextTime)
                    if playNotice { Self.speaker.speak(AVSpeechUtterance(string: Self.notice)) }
                    dismiss()
                    onStart()
                }
                .buttonStyle(EntryButtonStyle(color: .indigo, foreground: .white))
                .padding(.horizontal, 7)
                .padding(.top, 14)
            }
            .padding(16)
            .padding(.top, 24)
        }
        .background(Color(.systemGroupedBackground))
        .overlay(alignment: .topLeading) {
            Button("Close", systemImage: "xmark") { dismiss() }
                .labelStyle(.iconOnly).buttonStyle(.glass).buttonBorderShape(.circle)
                .padding(.leading, 16).padding(.top, 16)
        }
        .presentationDetents([.height(500), .large])
        .presentationDragIndicator(.visible)
    }

    private func choice(_ title: String, detail: String, play: Bool) -> some View {
        Button {
            playNotice = play
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title).foregroundStyle(.primary)
                    Text(detail).font(.footnote).foregroundStyle(.secondary)
                }
                Spacer()
                if playNotice == play {
                    Image(systemName: "checkmark").foregroundStyle(.indigo)
                }
            }
            .padding(.horizontal, 16).padding(.vertical, 12)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(playNotice == play ? .isSelected : [])
    }
}
```

## `Manent/Views/RecordingRecoveryView.swift`

```swift
import SwiftUI

struct RecordingRecoveryView: View {
    let issue: RecordingIssue
    let title: String
    let resume: (Bool) -> Void
    let finish: () -> Void
    let keepVoiceNote: () -> Void
    let delete: () -> Void
    let checkMic: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.46).ignoresSafeArea()
            VStack(alignment: .leading, spacing: 8) {
                Text(copy.heading).font(.headline).foregroundStyle(.primary)
                Text(copy.message).font(.subheadline).foregroundStyle(.secondary)
                VStack(spacing: 6) {
                    buttons
                }
                .padding(.top, 12)
            }
            .padding(20)
            .frame(maxWidth: 300)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 34))
            .environment(\.colorScheme, .light)
            .accessibilityAddTraits(.isModal)
        }
    }

    private var copy: (heading: String, message: String) {
        switch issue {
        case .phoneCall:
            ("Paused for your call", "Recording resumes when you come back. Nothing said during the call is recorded.")
        case .microphoneChanged:
            ("AirPods disconnected", "Now using the iPhone microphone. Keep iPhone near the people speaking.")
        case .noSound:
            ("We can’t hear anything", "No sound for 30 seconds. Check the microphone or move closer.")
        case .lowBattery:
            ("Battery at 10%", "Recording continues and is saved every minute, so nothing is lost if iPhone turns off. Plug in to be safe.")
        case .lowStorage:
            ("iPhone Storage Almost Full", "About 12 minutes of recording space left. Finish now, or keep going and Manent stops safely when space runs out.")
        case .veryShort:
            ("Only 40 Seconds Recorded", "Short recordings rarely make useful minutes. Keep it as a voice note, or delete it.")
        case .recoveredAfterClose:
            ("Recording Saved", "Manent closed while recording \(title). The first 32 minutes are safe on this iPhone.")
        case .unavailable:
            ("Microphone unavailable", "Check the microphone and try again.")
        }
    }

    @ViewBuilder
    private var buttons: some View {
        switch issue {
        case .phoneCall:
            choice("Resume", primary: true) { resume(true) }
        case .microphoneChanged:
            choice("OK", primary: true) { resume(false) }
        case .noSound, .unavailable:
            choice("Check Mic", primary: true, action: checkMic)
        case .lowBattery:
            choice("Keep Recording", primary: true) { resume(false) }
            choice("Finish Now", action: finish)
        case .lowStorage:
            choice("Finish Recording", primary: true, action: finish)
            choice("Keep Recording") { resume(false) }
        case .veryShort:
            choice("Keep as Voice Note", primary: true, action: keepVoiceNote)
            choice("Delete Recording", destructive: true, action: delete)
            choice("Keep Recording") { resume(true) }
        case .recoveredAfterClose:
            choice("Write Minutes", primary: true, action: finish)
            choice("Continue Recording") { resume(true) }
            choice("Delete Recording", destructive: true, action: delete)
        }
    }

    private func choice(_ title: String, primary: Bool = false, destructive: Bool = false,
                        action: @escaping () -> Void) -> some View {
        Button(title, role: destructive ? .destructive : nil, action: action)
            .fontWeight(.semibold)
            .buttonStyle(EntryButtonStyle(
                color: primary ? Color(red: 0.30, green: 0.25, blue: 0.89) : Color(.systemGray5),
                foreground: primary ? .white : destructive ? .red : .primary
            ))
    }
}
```

## `Manent/Views/ScheduleView.swift`

```swift
import SwiftUI

struct ScheduleView: View {
    @Environment(ManentStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let meetingID: UUID?
    let previousMeetingID: UUID?
    @State private var title: String
    @State private var start: Date
    @State private var end: Date
    @State private var recurrence: RepeatFrequency
    @State private var addToCalendar: Bool
    @State private var people: Set<UUID>
    @State private var agenda: String
    @State private var showDates = false
    @State private var showPeople = false

    init(meeting: Meeting? = nil, previousMeetingID: UUID? = nil, suggestedTitle: String = "",
         people: Set<UUID> = [], agenda: String = "") {
        meetingID = meeting?.id
        self.previousMeetingID = previousMeetingID
        _title = State(initialValue: meeting?.title ?? suggestedTitle)
        _start = State(initialValue: meeting?.scheduledStart ?? DemoData.now.addingTimeInterval(3600))
        _end = State(initialValue: meeting?.scheduledEnd ?? DemoData.now.addingTimeInterval(6300))
        _recurrence = State(initialValue: meeting?.recurrence?.frequency ?? .none)
        _addToCalendar = State(initialValue: meeting == nil || meeting?.calendarEventID != nil)
        _people = State(initialValue: people)
        _agenda = State(initialValue: agenda)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Meeting") { TextField("Title", text: $title) }
                Section {
                    Button { showDates = true } label: {
                        LabeledContent {
                            Text(start.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated).hour().minute()))
                                .foregroundStyle(.indigo)
                        } label: {
                            Label("Date", systemImage: "calendar")
                        }
                    }
                    .popover(isPresented: $showDates, arrowEdge: .top) {
                        ScheduleDatePicker(start: $start, end: $end)
                            .presentationCompactAdaptation(.popover)
                    }
                    Picker(selection: $recurrence) {
                        Text("Never").tag(RepeatFrequency.none)
                        Text("Daily").tag(RepeatFrequency.daily)
                        Text("Weekly").tag(RepeatFrequency.weekly)
                        Text("Monthly").tag(RepeatFrequency.monthly)
                        Text("Yearly").tag(RepeatFrequency.yearly)
                    } label: {
                        Label("Repeat", systemImage: "repeat")
                    }
                    NavigationLink {
                        Form { TextField("Agenda", text: $agenda, axis: .vertical) }
                            .navigationTitle("Agenda")
                    } label: {
                        LabeledContent {
                            Text(agenda.isEmpty ? "Add" : "Edit")
                        } label: {
                            Label("Agenda", systemImage: "list.bullet")
                        }
                    }
                }
                Section("People") {
                    if let organizer = store.person(store.currentPersonID) {
                        LabeledContent(organizer.name, value: "Organizer")
                    }
                    ForEach(store.people.filter { people.contains($0.id) }) { Text($0.name) }
                    Button { showPeople = true } label: {
                        Label("Add People", systemImage: "plus")
                    }
                }
                Section("Options") {
                    Toggle("Add to Apple Calendar", isOn: $addToCalendar)
                        .accessibilityHint("Demo only")
                }
            }
            .sheet(isPresented: $showPeople) { SchedulePeoplePicker(selection: $people) }
            .navigationTitle(meetingID == nil ? "New Meeting" : "Edit Meeting")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel", systemImage: "xmark") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", systemImage: "checkmark") {
                        if store.schedule(id: meetingID, title: title, start: start, end: end, repeatFrequency: recurrence,
                                          people: people, addToCalendar: addToCalendar, agenda: agenda, previousMeetingID: previousMeetingID) { dismiss() }
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.indigo)
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || end <= start)
                }
            }
        }
        .presentationDragIndicator(.visible)
    }
}
```

## `Manent/Views/SearchView.swift`

```swift
import SwiftUI

struct SearchView: View {
    @Environment(ManentStore.self) private var store
    @State private var query = ""
    @State private var scope: SearchScope = .all

    var body: some View {
        List {
            if query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                Section("Recent") {
                    ForEach(store.recentQueries, id: \.self) { recent in
                        Button {
                            query = recent
                        } label: {
                            Label {
                                Text(recent).foregroundStyle(.primary)
                            } icon: {
                                Image("SearchIconClockRecent").resizable().scaledToFit().frame(width: 21, height: 21)
                            }
                        }
                    }
                }
                Section("Browse") {
                    browse("Decisions", icon: "checkmark.circle.fill", color: .indigo, count: store.decisions.count) {
                        List(store.decisions) { decision in
                            NavigationLink(decision.text, value: AppRoute.meeting(decision.meetingID))
                        }
                    }
                    browse("Action Items", icon: "checklist", color: .orange, count: store.actions.filter { $0.status == .open }.count) {
                        List(store.actions) { action in
                            NavigationLink(action.title, value: AppRoute.action(action.id))
                        }
                    }
                    browse("Transcripts", icon: "text.page", color: .teal, count: store.recordings.count) {
                        List(store.transcripts) { line in
                            NavigationLink(line.text, value: AppRoute.transcript(line.meetingID, line.id))
                        }
                    }
                    browse("Series", icon: "repeat", color: .pink, count: store.series.count) {
                        List(store.series) { series in
                            Section(series.title) {
                                ForEach(store.meetings.filter { $0.seriesID == series.id }) { meeting in
                                    NavigationLink(meeting.title, value: AppRoute.meeting(meeting.id))
                                }
                            }
                        }
                    }
                    browse("People", icon: "person.2.fill", color: .indigo, count: store.people.count) {
                        List(store.people) { person in
                            Section(person.name) {
                                ForEach(store.actions.filter { $0.ownerID == person.id }) { action in
                                    NavigationLink(action.title, value: AppRoute.action(action.id))
                                }
                            }
                        }
                    }
                }
            } else {
                Picker("Results", selection: $scope) {
                    ForEach([SearchScope.all, .meetings, .actions, .transcripts], id: \.self) {
                        Text($0.rawValue.capitalized).tag($0)
                    }
                }
                .pickerStyle(.segmented)
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets())

                let results = store.search(query)
                let groups = [SearchScope.meetings, .transcripts, .actions]
                    .filter { scope == .all || scope == $0 }
                if !results.contains(where: { groups.contains(category(for: $0.target)) }) {
                    ContentUnavailableView.search(text: query)
                }
                ForEach(groups, id: \.self) { group in
                    let matches = results.filter { category(for: $0.target) == group }
                    if !matches.isEmpty {
                        Section(group.rawValue.capitalized) {
                            ForEach(matches) { result in
                                NavigationLink(value: route(for: result.target)) {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(result.title)
                                        if let excerpt = result.excerpt {
                                            Text(excerpt).font(.subheadline).foregroundStyle(.secondary)
                                        }
                                    }
                                }
                                .simultaneousGesture(TapGesture().onEnded { store.addRecentQuery(query) })
                            }
                        }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Search")
        .searchable(text: $query, prompt: "Meetings, actions, transcripts")
        .onSubmit(of: .search) { store.addRecentQuery(query) }
        .toolbar { ToolbarItem(placement: .topBarTrailing) { ProfileLink() } }
    }

    private func browse<Content: View>(
        _ title: String, icon: String, color: Color, count: Int, @ViewBuilder content: () -> Content
    ) -> some View {
        NavigationLink {
            content().navigationTitle(title)
        } label: {
            HStack {
                Label {
                    Text(title)
                } icon: {
                    Image(systemName: icon)
                        .font(.system(size: 16))
                        .foregroundStyle(.white)
                        .frame(width: 30, height: 30)
                        .background(color, in: RoundedRectangle(cornerRadius: 8))
                }
                Spacer()
                Text(count, format: .number).foregroundStyle(.secondary)
            }
        }
    }

    private func category(for target: SearchTarget) -> SearchScope {
        switch target {
        case .meeting: .meetings
        case .action: .actions
        case .transcript: .transcripts
        }
    }

    private func route(for target: SearchTarget) -> AppRoute {
        switch target {
        case .meeting(let id): .meeting(id)
        case .action(let id): .action(id)
        case .transcript(let meeting, let segment): .transcript(meeting, segment)
        }
    }
}
```

## `Manent/Views/SpeakerReviewView.swift`

```swift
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
```

## `Manent/Views/TranscriptDetailView.swift`

```swift
import SwiftUI

struct TranscriptDetailView: View {
    @Environment(ManentStore.self) private var store
    let meetingID: UUID
    let segmentID: UUID

    var body: some View {
        if let meeting = store.meeting(meetingID),
           let line = store.transcripts.first(where: { $0.id == segmentID && $0.meetingID == meetingID }) {
            List {
                Section(meeting.title) {
                    Text(line.text)
                    let minutes = Int(line.startSeconds) / 60
                    let seconds = Int(line.startSeconds) % 60
                    Text(String(format: "%d:%02d", minutes, seconds)).foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Transcript")
        } else {
            ContentUnavailableView("Transcript unavailable", systemImage: "text.page")
        }
    }
}
```

## `Manent/Views/VerifyEmailView.swift`

```swift
import SwiftUI

struct VerifyEmailView: View {
    @Environment(ManentStore.self) private var store
    let email: String
    @State private var code = ""
    @State private var status: String?
    @FocusState private var focused: Bool

    var body: some View {
        EmailLayout(title: "Verify Your Email", subtitle: "Enter the 6-digit code we sent to\n\(email).") {
            TextField("6-digit code", text: $code, prompt: Text(""))
                .keyboardType(.numberPad).textContentType(.oneTimeCode)
                .focused($focused)
                .onChange(of: code) { _, value in
                    code = String(value.filter { "0123456789".contains($0) }.prefix(6))
                    status = nil
                }
                .modifier(EntryField())
        } controls: {
            Button("Verify and Continue") {
                if !store.verifyDemoCode(email: email, code: code) {
                    status = "Incorrect verification code."
                }
            }
            .buttonStyle(EntryButtonStyle(color: indigo, foreground: .white))
            .disabled(code.count != 6)
            .padding(.leading, 4).padding(.trailing, 12)
            Button("Resend Code") {
                guard store.requestDemoCode(email: email) else { return }
                code = ""
                status = "Demo code resent."
                focused = true
            }
            .frame(minHeight: 50)
            if let status {
                Text(status).font(.footnote).foregroundStyle(.secondary)
            }
        }
        .onAppear { focused = true }
    }
}
```

## `Manent/Views/VidurPreview.swift`

```swift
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
```

## `Manent/Views/WelcomeView.swift`

```swift
import SwiftUI

struct WelcomeView: View {
    @Environment(ManentStore.self) private var store
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        NavigationStack {
            GeometryReader { geometry in
                ScrollView {
                    VStack(spacing: 0) {
                        logo
                            .padding(.top, max(36, 186 - geometry.safeAreaInsets.top))
                        Text("Manent")
                            .font(.system(size: 44, weight: .bold, design: .rounded))
                            .tracking(-0.66)
                            .foregroundStyle(colorScheme == .light ? Color(red: 0.118, green: 0.106, blue: 0.294) : .primary)
                            .padding(.top, 36)
                        Text("Words fly. Manent stays.")
                            .font(.title3)
                            .foregroundStyle(.secondary)
                            .padding(.top, 8)
                        Spacer(minLength: 30)
                        Text("Your recordings stay on this iPhone.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .padding(.bottom, 18)
                        Button {
                            store.enterDemo(provider: .apple)
                        } label: {
                            Label("Continue with Apple", systemImage: "apple.logo")
                        }
                        .buttonStyle(EntryButtonStyle(color: .black, foreground: .white))
                        NavigationLink("Continue with Email") { EmailEntryView() }
                            .buttonStyle(EntryButtonStyle(color: Color(.secondarySystemFill), foreground: indigo))
                            .padding(.top, 8)
                        Button("Not Now") { store.enterDemo(provider: .guest) }
                            .frame(minHeight: 50)
                            .padding(.top, 14)
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 32)
                    .frame(width: geometry.size.width)
                    .frame(minHeight: geometry.size.height)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
            .background {
                LinearGradient(stops: [
                    .init(color: colorScheme == .light ? Color(red: 0.933, green: 0.933, blue: 1) : Color(.systemGroupedBackground), location: 0),
                    .init(color: colorScheme == .light ? Color(red: 0.969, green: 0.969, blue: 0.988) : Color(.systemBackground), location: 0.55),
                    .init(color: Color(.systemBackground), location: 1)
                ], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
            }
            .tint(indigo)
        }
    }

    private var logo: some View {
        RoundedRectangle(cornerRadius: 29)
            .fill(LinearGradient(
                colors: [Color(red: 0.427, green: 0.388, blue: 1), Color(red: 0.227, green: 0.184, blue: 0.788)],
                startPoint: .topLeading, endPoint: .bottomTrailing
            ))
            .frame(width: 128, height: 128)
            .overlay { artwork("WelcomeLogoMarkManent", width: 93.75).offset(x: -1.25, y: 1.25) }
            .shadow(color: indigo.opacity(0.35), radius: 16, y: 16)
            .background {
                // Decoration uses the icon as its anchor and does not set the column width.
                ZStack {
                    artwork("WelcomeAmbientGlow", width: 480).blur(radius: 44).offset(x: 9, y: 20)
                    artwork("WelcomeAmbientGlow2", width: 440).blur(radius: 48).offset(x: 153, y: 132)
                    artwork("WelcomeGlow", width: 340).blur(radius: 26)
                    artwork("WelcomeHaloRing", width: 420)
                    artwork("WelcomeHaloRing1", width: 300)
                }
                .allowsHitTesting(false)
            }
            .accessibilityHidden(true)
    }
}
```
