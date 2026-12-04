# Phase 1 UI comparison

See the [4 December frame and prototype recheck](FIGMA_RECHECK.md) for the linked storage alert and current parity gaps.

Screenshots below came from Simulator’s Save Screen command on iPhone 17 Pro, iOS 26.2, on 3 December 2026. References link to individual Figma frames. The Figma project is unchanged.

The simulator rendered these screens, and the table identifies which controls were tested. Partial means that the screenshot or tested controls revealed differences or left other states unchecked. Screens without captures are listed separately.

## O1 · Onboarding · Record

Figma [2479:77309](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-77309). Interaction verification **Partial**.

Continue passed. Skip and waveform-card tap unverified. Illustration and dark appearance differ.

![01-onboarding-record](Screenshots/01-onboarding-record.png)

## O2 · Onboarding · Minutes

Figma [2479:77329](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-77329). Interaction verification **Partial**.

Continue passed. Skip unverified. Illustration and dark appearance differ.

![02-onboarding-minutes](Screenshots/02-onboarding-minutes.png)

## O3 · Onboarding · Vidur

Figma [2479:77349](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-77349). Interaction verification **Verified**.

Get Started reached Welcome. Illustration differs.

![03-onboarding-vidur](Screenshots/03-onboarding-vidur.png)

## O4 · Welcome

Figma [2479:77377](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-77377). Interaction verification **Partial**.

Email link passed. Guest and Apple not exercised. Icon and text are centered. Halo and blur differ.

![04-welcome-dark](Screenshots/04-welcome-dark.png)

![05-welcome-light](Screenshots/05-welcome-light.png)

## O5 · Continue with Email

Figma [2479:77464](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-77464). Interaction verification **Verified**.

Empty state, valid address and Send Code tested. Simulator hardware keyboard suppressed the on-screen keyboard.

![06-email-empty](Screenshots/06-email-empty.png)

![07-email-populated](Screenshots/07-email-populated.png)

## O6 · Verify email

Figma [2479:77530](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-77530). Interaction verification **Verified**.

Disabled state, wrong code, resend and valid code tested. Native autofill presentation unverified.

![08-verify-empty](Screenshots/08-verify-empty.png)

![09-verify-invalid](Screenshots/09-verify-invalid.png)

![10-verify-resent](Screenshots/10-verify-resent.png)

## A2 · Meetings home

Figma [2479:75862](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-75862). Interaction verification **Partial**.

Up Next, See All and Create worked. Date tile routes, profile and toolbar not fully tested.

![11-meetings](Screenshots/11-meetings.png)

## A3 · Create menu

Figma [2479:75931](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-75931). Interaction verification **Partial**.

Menu and Schedule Meeting tested. Native iOS places menu items in reverse visual order. Import and new recording menu branches untested.

![12-create-menu](Screenshots/12-create-menu.png)

## A4 · All meetings · Upcoming

Figma [2479:80808](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-80808). Interaction verification **Partial**.

See All reached this screen. Row layout differs and search stays within the list.

![23-all-meetings](Screenshots/23-all-meetings.png)

## C1 · New meeting

Figma [2479:76420](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-76420). Interaction verification **Partial**.

New Meeting opened. Empty save was visibly disabled. Native form spacing and header styling differ.

![13-new-meeting-empty](Screenshots/13-new-meeting-empty.png)

## C3 · Date and time

Figma [2479:76510](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-76510). Interaction verification **Partial**.

Date & Time opened. Native date fields use a pushed form instead of the Figma popover.

![16-meeting-date-time](Screenshots/16-meeting-date-time.png)

## C4 · Add people

Figma [2479:76564](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-76564). Interaction verification **Verified**.

Opened the people picker, toggled Maya, returned to the form. Native switches differ from the design.

![15-add-people](Screenshots/15-add-people.png)

## C5 · Ready to schedule

Figma [2479:76631](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-76631). Interaction verification **Partial**.

Title enabled save. Save was visible but Simulator automation did not expose it. Store save passed separately.

![14-new-meeting-populated](Screenshots/14-new-meeting-populated.png)

## D1 · Prepare meeting

Figma [2479:76761](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-76761). Interaction verification **Partial**.

Up Next and Start Recording worked. This mock skips the authored recording notice.

![17-meeting-preparation](Screenshots/17-meeting-preparation.png)

## B2 · Recording

Figma [2479:76006](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-76006). Interaction verification **Partial**.

Timer, pause, bookmark, resume and stop passed. Minimize, note, live-transcript toggle and Photos picker unverified. Notice, waveform motion and photo editor differ.

![18-recording](Screenshots/18-recording.png)

## B3 · Finish recording

Figma [2479:76068](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-76068). Interaction verification **Partial**.

Finish advanced to processing. Cancel was not exercised. Uses a native alert.

![20-finish-confirmation](Screenshots/20-finish-confirmation.png)

## B2 · Recording · Paused · Bookmarked

Figma [2501:13975](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2501-13975). Interaction verification **Partial**.

Pause and bookmark state captured. Remaining controls unverified.

![19-recording-paused-bookmark](Screenshots/19-recording-paused-bookmark.png)

## B4 · Writing minutes

Figma [2479:76132](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-76132). Interaction verification **Partial**.

Progress reached the record. Speaker review is skipped and progress rows are reduced.

![21-meeting-after-finish](Screenshots/21-meeting-after-finish.png)

## P1 · Meeting record · Minutes

Figma [2479:80929](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-80929). Interaction verification **Partial**.

Processing opened the shared record. Segmented views, speaker review and sharing are pending.

![22-record-ready](Screenshots/22-record-ready.png)

## Captures pending in the 3 December baseline

| Screen | Figma node | Interaction verification | Outstanding correction |
|---|---|---|---|
| A4a · All meetings · Earlier | [2479:80888](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-80888) | Not Started | Earlier is selectable in code. No rendered evidence. |
| E1 · Choose audio file | [2479:76810](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-76810) | Not Started | Native audio-only Files picker. No fixture Files screenshot or simulator operation verified. |
| E2 · Import audio | [2479:76851](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-76851) | Not Started | Import metadata form and replacement picker. Store tested; audio processing and file copying are simulated. |
| B6e · Transcript | [2479:80519](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-80519) | Not Started | Result opens an exact excerpt. Full transcript list, player, search and filters remain pending. |
| F1 · Actions | [2479:76889](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-76889) | Not Started | Grouped list, filters and actions are wired. Simulator AX exposed the tab bar as one container. |
| F1a · Actions filter | [2479:80273](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-80273) | Not Started | Native assignment picker and completion toggle are wired. |
| F2 · Action detail | [2479:76933](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-76933) | Not Started | Edit, completion and mock reminder are wired. Evidence playback and designed reminder sheet differ. |
| F3 · New action | [2479:76969](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-76969) | Not Started | Owner, due date, meeting and notes are editable. Popover choices use native pickers or pushed forms. |
| F1b · Actions · completed shown | [2676:17676](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2676-17676) | Not Started | Completion list state is wired. Store completion and reopen passed. |
| G1 · Search | [2479:77008](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-77008) | Not Started | Recent and browse lists are wired. Some browse destinations diverge from authored prototype links. |
| G2 · Search results | [2479:77056](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-77056) | Not Started | Grouped local results by category. Store search passed. |
| Search · No results | [2479:67383](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-67383) | Not Started | Native no-results state. No simulator evidence. |
| G3 · Vidur | [2479:77094](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-77094) | Not Started | Prompt sheet, suggestions and free-form input are wired. Only the launch suggestion has an authored link in the inspected Figma frame. |
| G4 · Vidur answer | [2479:77139](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-77139) | Not Started | Evidence-backed demo replies or no-evidence state. Source opens transcript; Figma links the first source to the meeting record. |
| H1 · Profile | [2479:77191](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-77191) | Not Started | Profile still exposes only basic demo identity, counts and session exit. Design settings destinations are pending. |
| R5 · Couldn’t finish the minutes | [2662:16393](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2662-16393) | Not Started | Short simulated capture triggers failure. Retry passed at store level only. |
| D · A2 · Meetings home (dark) | [2665:17329](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2665-17329) | Not Started | Semantic colors are used. Corresponding dark frame was reviewed from Figma only. |
| D · F1 · Actions (dark) | [2665:17670](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2665-17670) | Not Started | Semantic colors. Dark Figma frame reviewed only. |
| D · G1 · Search (dark) | [2665:17869](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2665-17869) | Not Started | Semantic colors. Dark Figma frame reviewed only. |

## Prototype differences

- Authored reactions confirm onboarding Continue / Skip / Get Started, Welcome provider destinations, the email push and back transitions, and verification into Meetings. The resend control was visible but had no authored reaction in the inspected frame. The local resend status is a demo behavior.
- Meetings Up Next opens preparation. The prototype Start Recording first opens [Recording notice](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2661-16257). This mock opened Recording directly in the captured walkthrough.
- Recording Pause, Bookmark, Stop and transcript states are authored. The finish confirmation body was visible, but its button reactions were not exposed in the frame-level audit. The simulator Finish result was observed independently. Figma Writing Minutes links to [Name speakers](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-76174), which then links to the record. The app currently proceeds directly.
- All Meetings uses authored Upcoming and Earlier states. The authored Search button leads to Search. The current in-list search field is a deviation.
- Animations such as Smart Animate, component timing, and native sheet transitions were not frame-by-frame verified. Nested component variables and targets beyond the recorded reaction audits remain pending.
- Simulator AX exposed the native app tab bar as a single container in this run and omitted some visible navigation toolbar controls. A coordinate action also returned noWindowsAvailable. This limited save, tab switching, and coverage of Actions, Search, Vidur, Profile and related dark states.
- The Welcome icon position and 16-point provider inset were checked relative to the simulated frame. Ambient rings and blur still differ. The screenshots show a hard cyan form and reduced ring visibility. This is a remaining correction.
- The simulator was connected to a hardware keyboard for the sign-in walkthrough. Actual software keyboard and QuickType visual states remain unverified. There is no simulator screenshot for any pending screen in this report.

## 4 December corrected screens

The original captures above are the pre-correction walkthrough. These new iPhone 17 Pro images show only newly implemented or corrected screens. The DEBUG recovery scenarios do not alter device conditions.

![welcome glow](Screenshots/24-welcome-glow.png)

![recording notice](Screenshots/25-recording-notice.png)

![speaker review](Screenshots/26-speaker-review.png)

![meeting record](Screenshots/27-meeting-record.png)

![record actions](Screenshots/28-record-actions.png)

![keep private](Screenshots/29-keep-private.png)

![share recipients](Screenshots/30-share-recipients.png)

![schedule date popover](Screenshots/31-schedule-date-popover.png)

![schedule people](Screenshots/32-schedule-people.png)

![storage alert](Screenshots/33-storage-alert.png)

![phone call paused](Screenshots/34-phone-call-paused.png)

![low battery](Screenshots/35-low-battery.png)

![microphone changed](Screenshots/36-microphone-changed.png)

![minutes failure](Screenshots/37-minutes-failure.png)

![unclear transcript](Screenshots/38-unclear-transcript.png)
