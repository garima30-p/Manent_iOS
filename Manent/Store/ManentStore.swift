import Foundation
import Observation

@MainActor
@Observable
final class ManentStore {
    let now: Date
    let workspace = DemoData.workspace
    let currentPersonID = DemoData.id(3)
    private(set) var settings = DemoData.settings
    private(set) var account: UserAccount?
    private(set) var meetings = DemoData.meetings
    private(set) var actions = DemoData.actions
    private(set) var recentQueries = ["budget", "launch date"]
    let people = DemoData.people
    let series = [DemoData.series]
    let decisions = DemoData.decisions
    let transcripts = DemoData.transcripts
    let recordings = [DemoData.recording]
    let speakerTracks = [DemoData.speaker]
    let participants = DemoData.participants
    let minutesDocuments = [DemoData.minutes]
    let minutesVersions = [DemoData.draft]
    let evidence = [DemoData.evidence]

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

    func signOut() {
        account = nil
        settings.activeWorkspaceID = nil
        meetings = DemoData.meetings
        actions = DemoData.actions
        recentQueries = ["budget", "launch date"]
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

    func toggleAction(_ id: UUID) {
        guard let index = actions.firstIndex(where: { $0.id == id && $0.workspaceID == workspace.id }) else { return }
        let complete = actions[index].status == .open
        actions[index].status = complete ? .done : .open
        actions[index].completedAt = complete ? now : nil
        actions[index].completedByID = complete ? currentPersonID : nil
        actions[index].updatedAt = now
    }

    func addAction(title: String, meetingID: UUID?) {
        let title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !title.isEmpty, meetingID == nil || meetingID.flatMap(meeting) != nil else { return }
        actions.append(ActionItem(id: UUID(), workspaceID: workspace.id, meetingID: meetingID,
                                  title: title, ownerID: currentPersonID, assignedByID: currentPersonID,
                                  status: .open, evidenceIDs: [], createdAt: now, updatedAt: now))
    }

    func schedule(title: String, start: Date, end: Date) {
        let title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !title.isEmpty, end > start else { return }
        meetings.append(Meeting(id: UUID(), workspaceID: workspace.id, title: title, scheduledStart: start,
                                scheduledEnd: end, timeZoneID: DemoData.zoneID, state: .scheduled,
                                source: .microphone, createdAt: now, updatedAt: now))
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
