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
