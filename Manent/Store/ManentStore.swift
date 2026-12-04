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
