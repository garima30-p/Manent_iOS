# Feature execution traces

## A. A new user enters as a guest

1. App/ManentApp.swift creates ManentStore and injects it. AppRootView first sees a nil account and incomplete onboarding.
2. `OnboardingView` stores its page locally. Skip or Get Started calls completeOnboarding and sets settings.onboardingCompleted.
3. Root renders WelcomeView. Not Now calls enterDemo(provider: .guest), which sets active workspace and creates UserAccount using the fixture owner ID.
4. Root observes the account and presents MainTabs on Meetings. Apple takes the same path with .apple. No Apple authorization occurs.
5. The email route pushes EmailEntryView. Send Code calls requestDemoCode with a normalized address. Success updates pendingDemoEmail and pushes VerifyEmailView. The view limits input to six digits. verifyDemoCode checks the fixed code and pending address, clears it and enters the email demo. Invalid values keep the user in place. Resend updates the local pending request without sending email.

## B. Schedule with participants and open details

1. MeetingsView.swift / MeetingsView opens ScheduleView from Create → Schedule Meeting. Draft title, times, repeat, selected IDs, agenda and calendar flag live in local state.
2. `ScheduleDatePicker` is a popover with start/end bindings. Change day and it preserves start time and duration. Time fields mutate their bindings directly. Add People presents SchedulePeoplePicker with a local ID set. Done copies that set into the schedule draft. NewDemoPersonView invokes addDemoPerson and returns the new or deduplicated ID. That person is stored immediately, even if the outer form is canceled.
3. ScheduleView Save calls ManentStore.schedule. It validates title, interval and known people before creating a scheduled Meeting with UUID, participant joins and agenda entry. Calendar selection writes a synthetic event ID. A repeat selection writes RecurrenceRule, with no occurrence generation.
4. Successful Save dismisses. Upcoming recalculates. Tap the row and AppRoute.meeting opens MeetingDetailView; the scheduled state renders preparation. Agenda, participants and prior open actions come from shared state. Agenda edit is bound text, not AgendaItem rows.
5. Preparation Edit presents ScheduleView with existing drafts. The same store method edits the meeting and reconciles selected people; non-scheduled state fails validation. Follow-up prepopulates a title and previousMeetingID when creating. Prior simulator evidence reaches the date and people UI, but does not establish calendar-day selection or final Save.

## C. Record, make annotations and reach the record

1. New Recording or preparation Start opens RecordingNoticeView, except when resuming or skipping. Manual disclosure plays nothing. Play a Short Notice speaks using AVSpeechSynthesizer. Confirm saves skip preference, dismisses and invokes the presenter’s callback. Its sheet onDismiss starts capture and presents the full-screen view. Closing the notice does not start a session.
2. ManentStore.beginDemoCapture creates one DemoCaptureSession if none exists. `DemoCaptureView` renders elapsed time from TimelineView and duration(at:). Pause accumulates elapsed and clears resumedAt. Resume sets resumedAt. Minimize dismisses without dropping the session; the Meetings banner can reopen it.
3. Note editing is local until save appends a trimmed note and elapsed offset. Bookmark writes an offset. Transcript visibility writes a flag. PhotosPicker loads optional bytes into the session subject to a size guard. No microphone audio is acquired.
4. Stop → Finish calls DemoCaptureView.finish, then finishActiveDemoCapture and finishDemoCapture. On valid title/duration and a valid scheduled target where applicable, it writes meeting state/dates, recording metadata, bookmarks and notes. Parent method stores photo by meeting ID and clears capture. The job is queued. New recording/import uses the returned ID; existing scheduled detail updates by state.
5. DemoProcessingView advances a task. updateDemoProcessing creates demo tracks, transcript and evidence, then inserts a draft document/version, suggestions and decision. When pending, MeetingDetailView shows SpeakerReviewView. The processing Next link can also open it. Assigning a person updates participant and speaker relations without replacing segment IDs. Samples are spoken fixture text. Remember Voices writes only preference.
6. Done calls finishSpeakerReview and transitions to recordReady, or records early completion before processing finishes. MeetingRecordView reads the draft. Choosing Keep as Voice Note in short recovery saves without a minutes job.

## D. Process failure and retry

1. DEBUG Fail minutes on Finish arms a flag and uses the standard finish alert. On successful finish the flag moves to a meeting-specific set. At completion updateDemoProcessing consumes it, marks the job failed and leaves existing transcript/evidence readable.
2. Open Transcript pushes MeetingTranscriptView and does not start a retry. Try Again calls retryDemoProcessing, which resets state, progress, stage and error and increments attempt. The view task is keyed to that attempt. Existing speaker tracks prevent transcript duplication. The next attempt can produce minutes.
3. The failure and opening retained transcript were simulator-observed. Retry was store-tested. UI retry after backing out of the transcript was not established by the recorded run.
4. Other DEBUG states set RecordingIssue, pause on the call scenario or set fixture elapsed time. Clear/Resume keeps capture, finish commits, delete discards live data, and Check Mic opens a mock check. Real disk exhaustion, checkpoint recovery and restart restoration are missing.

## E. Create, complete and search an action

1. ActionsView.swift / ActionsView opens ActionEditor. Draft fields capture title, owner, optional meeting, due date and notes. Save passes them to saveAction. Valid input produces an open ActionItem with a UUID, or updates fields on an existing ID. Success dismisses and lists regroup.
2. The action list and ActionDetailView can complete/reopen; completion on someone else’s action may prompt. toggleAction updates status, completed date/person and timestamp. Reopening clears completion metadata. Related views retrieve the same store row. Reminder confirmation records a local ID for an open action assigned to somebody else.
3. SearchView.swift / SearchView supplies the query to ManentStore.search. An action title can match even after completion. AppRoute.action opens the current ActionDetailView. History writes separately through addRecentQuery. Store-level create/edit/toggle/search evidence exists, but the full corrected simulator tab sequence is not recorded.

## F. Find transcript content

1. SearchView reads query and filter. search returns a SearchResult with .transcript(meetingID:segmentID:) when an included transcript segment matches and the meeting resolves.
2. SearchView.route(for:) maps its target to AppRoute.transcript. App destination resolves TranscriptDetailView, which validates the meeting and segment and renders an excerpt with timestamp. A meeting result is independent and opens MeetingDetailView. No automatic push from excerpt to full transcript exists.
3. Record More → Show Transcript and processing failure → Open Transcript use MeetingTranscriptView. Local query and unclear flag filter rows. When a row has an evidence reference, it opens DemoEvidencePlayer. It speaks the excerpt and does not seek within original media.

## Remaining surfaces and boundaries

| Feature | Current implementation and cutoff |
|---|---|
| Import | Meetings uses the system audio file picker, then DemoImportView. Replacement updates filename and inferred title. Save supplies filename, chosen date, optional series and zero duration to finishDemoCapture. Returns a meeting ID for processing. No media file is copied, retained or decoded. |
| Record and review | MeetingRecordView chooses Minutes, Actions or Decisions locally. Review opens the applicable segment. Accept/Dismiss calls resolveSuggestion. Accept creates ActionItem; Dismiss only removes title. Decisions can be added, inspected and marked reviewed. People reads participant links. More opens details, follow-up, transcript, summary editor, formal preview or a soft delete confirmation. |
| Minutes history and approval | Draft generated from fixtures and notes. MinutesSummaryEditor calls editSummary against the current version. Formal Minutes is a display. There is no immutable revision history, formal approval or signature flow. |
| Sharing/private/export | Recipient and format selection in DemoMinutesSharingView. Add someone can create a person. Confirm writes IDs through shareDemoMinutes, with count feedback only. Keep Private sets a meeting flag. No renderer, delivery, persisted format or export. |
| Vidur | VidurPreview asks with local state, simple keyword rules and fixture evidence/actions. Source link can open meeting; related item opens action. No AI, speech transcription or durable Vidur history. |
| Profile and integrations | ProfileView shows a person, photo and derived stats. ProfileEditor saves draft values. Local setters handle language, format, quality, keep-audio, voice memory, calendar, contacts, notifications and backup. No actual OS authorization or backup. Several grouped rows are static. Account opens from the avatar and prompts before signOut. |
| Sign-out | signOut restores fixture records, discards demo changes and clears account. Other AppSettings values persist for the process, including onboarding. Root becomes Welcome. When the process is killed, no runtime values are persisted. |
