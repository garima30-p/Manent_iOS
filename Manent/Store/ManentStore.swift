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
    let people = DemoData.people
    let series = [DemoData.series]
    let decisions = DemoData.decisions
    let transcripts = DemoData.transcripts
    private(set) var recordings = [DemoData.recording]
    let speakerTracks = [DemoData.speaker]
    private(set) var participants = DemoData.participants
    private(set) var minutesDocuments = [DemoData.minutes]
    private(set) var minutesVersions = [DemoData.draft]
    let evidence = [DemoData.evidence]
    var capture: DemoCaptureSession?
    private(set) var capturePhotos: [UUID: Data] = [:]
    private(set) var jobs: [ProcessingJob] = []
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
        meetings.filter { $0.actualStart != nil }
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
        minutesDocuments = [DemoData.minutes]
        minutesVersions = [DemoData.draft]
        participants = DemoData.participants
        capture = nil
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

    func person(_ id: UUID) -> Person? {
        people.first { $0.id == id && $0.workspaceID == workspace.id }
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
                  addToCalendar: Bool = false, agenda: String = "") -> Bool {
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
            meetings.append(Meeting(id: meetingID, workspaceID: workspace.id, title: title,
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

    func beginDemoCapture(meetingID: UUID?, title: String) {
        guard capture == nil else { return }
        capture = DemoCaptureSession(meetingID: meetingID, title: title)
    }

    func finishActiveDemoCapture() -> UUID? {
        guard let session = capture,
              let id = finishDemoCapture(meetingID: session.meetingID, title: session.title,
                                         duration: session.duration(at: .now), markers: session.markers,
                                         captures: session.notes) else { return nil }
        capturePhotos[id] = session.photo
        capture = nil
        return id
    }

    func finishDemoCapture(meetingID: UUID?, title: String, duration: Double, markers: [Double],
                           captures: [(text: String, offset: Double)], filename: String? = nil,
                           recordedAt: Date? = nil, seriesID: UUID? = nil) -> UUID? {
        let title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !title.isEmpty, duration >= 0 else { return nil }
        let source: CaptureSource = filename == nil ? .microphone : .importedAudio
        let start = recordedAt ?? now
        let id: UUID
        if let meetingID {
            guard let index = meetings.firstIndex(where: { $0.id == meetingID && $0.state == .scheduled }) else { return nil }
            id = meetingID
            meetings[index].state = .processing
            meetings[index].actualStart = start
            meetings[index].actualEnd = start.addingTimeInterval(duration)
        } else {
            id = UUID()
            meetings.append(Meeting(id: id, workspaceID: workspace.id, seriesID: seriesID, title: title,
                                    actualStart: start, actualEnd: start.addingTimeInterval(duration),
                                    timeZoneID: DemoData.zoneID, state: .processing, source: source,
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
        jobs.append(ProcessingJob(id: UUID(), meetingID: id, recordingID: recording.id,
                                 stage: .minutesGeneration, state: .queued, progress: 0, attempt: 0))
        return id
    }

    func updateDemoProcessing(for meetingID: UUID, progress: Double) {
        guard let index = jobs.firstIndex(where: { $0.meetingID == meetingID }),
              jobs[index].state != .succeeded, jobs[index].state != .failed,
              let meetingIndex = meetings.firstIndex(where: { $0.id == meetingID }) else { return }
        jobs[index].state = .running
        jobs[index].progress = progress
        guard progress >= 1 else { return }
        if jobs[index].attempt == 0,
           let recording = recordings.first(where: { $0.id == jobs[index].recordingID }),
           recording.source == .microphone, recording.durationSeconds < 3 {
            jobs[index].state = .failed
            jobs[index].failureMessage = "The simulated recording is too short to prepare minutes."
            return
        }
        let section = MinutesSection(id: UUID(), key: "notes", title: "Notes",
                                     body: notes.filter { $0.meetingID == meetingID }.map(\.text).joined(separator: "\n"),
                                     order: 0, evidenceIDs: [])
        let versionID = UUID()
        let documentID = UUID()
        minutesDocuments.append(MinutesDocument(id: documentID, meetingID: meetingID, currentVersionID: versionID))
        minutesVersions.append(MinutesVersion(id: versionID, documentID: documentID, number: 1, state: .draft,
                                              sections: section.body.isEmpty ? [] : [section], attendance: [],
                                              decisions: [], actions: [], meetingTitle: meetings[meetingIndex].title,
                                              createdAt: now, createdBy: currentPersonID))
        jobs[index].state = .succeeded
        meetings[meetingIndex].state = .recordReady
    }

    func retryDemoProcessing(for meetingID: UUID) {
        guard let index = jobs.firstIndex(where: { $0.meetingID == meetingID && $0.state == .failed }) else { return }
        jobs[index].state = .queued
        jobs[index].progress = 0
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
            $0.workspaceID == workspace.id && $0.title.localizedCaseInsensitiveContains(query)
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
