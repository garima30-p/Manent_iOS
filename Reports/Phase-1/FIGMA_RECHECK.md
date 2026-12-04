# Manent · Figma recheck and corrections

## 4 December implementation follow-up

This section records what changed after the baseline recheck below. Xcode 26.2 built and ran the corrected app on iPhone 17 Pro with iOS 26.2. The updated [tracker](../../UI_TRACKER.md) has 54 of 266 frames with some implementation (20.30%). This is a coverage count, not a parity score.

| Checklist item | Corrected behavior | Verification and remaining differences |
|---|---|---|
| Recording recovery | DEBUG capture menu can trigger low storage, battery, phone call, microphone change, no sound, short capture, recovered capture and minutes failure. The settings of the Mac and simulator were unaffected. | Low-storage Finish and Keep Recording, call Resume, battery Keep Recording, and microphone OK passed in Simulator. Short voice note and simulated recovery passed in the store. No-sound branches and other choices need UI tests. Automatic storage exhaustion, background checkpoints and restart restoration are unimplemented. |
| Scheduling | Date opens a graphical calendar popover. Add People is a sheet with contact search, checkmarks, New Person and Done. | Opened and dismissed date popover. Selected Maya and verified Done returned her to the draft. Calendar-day changes and final UI Save remain unverified. Contacts are demo data. |
| Recording Notice | Start Recording opens a notice with spoken or manual disclosure and a skip preference. Cancel returns to preparation, and confirm starts the capture. | Cancel, reopen, manual disclosure and Start Recording passed. Local text-to-speech and skip preference need simulator verification. |
| Speakers and processing | Transcript and speaker stages precede minutes. Suggested names attach to the same transcript. Failure retains transcript and allows retry. | Named Garima and reached the record with Done. The failed job opened the unclear transcript. Retry and keeping IDs across retries passed in the store. Full player, microphone check and voice-memory screens remain incomplete. |
| Meeting record | Added the people card, review banner, record segments, action accept/dismiss, decisions, evidence, minutes editor, follow-up, More, private and mock sharing flows. | Opened the record and Actions, accepted and dismissed suggestions, kept minutes private and opened recipient selection. Full decision editing/history, formal minutes workflow, playback controls, exact alerts, complete delivery states and all More actions need work. |
| Other known differences | Restored some Welcome blur, added All Meetings date badges and global Search routing, and routed Vidur’s first source to the meeting record. | Welcome captured. Search and Vidur route changes type-checked and need a runtime walkthrough. Remaining onboarding artwork, menu order, dark states and Profile are listed in the baseline. |

In an Xcode **Debug** run, open a recording and tap the ladybug beside the title. Pick a condition from **Simulate recording issue**. You do not need to change storage, battery or microphone settings. **Fail minutes on Finish** uses the normal finish confirmation before simulating a failed job. The Release sources type-check without this menu.

See the [corrected simulator captures](UI_COMPARISON.md#4-december-corrected-screens) and [updated visual flow](USER_FLOW.html). The original Figma file was used read-only.

## Baseline review before corrections

4 December 2026

**Parity is still incomplete.** This pass reopened the individual Figma frames for all 38 tracker rows with Phase 1 implementation and the 11 recording recovery frames. The minutes failure frame is in both groups. The linked alert component is an additional reference. The 228 tracker rows without implementation have no app screen against which to verify parity.

The comparison reuses the 23 simulator PNGs from 3 December. Screens without a PNG were checked against SwiftUI source where available. No fresh simulator run or pixel-level verification was performed. Earlier runtime observations are linked in the comparison report.

## Linked storage alert

The selected [alert component](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2661-16718) is inside [R3 · Storage almost full](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2661-16640). The design dims the active recording screen behind a rounded light panel. Purple **Finish Recording** sits above neutral **Keep Recording**. The warning describes approximately twelve minutes of capacity and a safe stop if storage runs out.

The closest app evidence is the ordinary [finish confirmation](Screenshots/20-finish-confirmation.png). That is a different state. There is currently a low-storage enum case in the app models, with no capture alert or behavior attached to it. The short-capture check in the store instead produces a mock minutes failure. It does not implement the Figma voice-note and deletion choices.

## Major differences

- Entry screens still differ in onboarding artwork and Welcome halo and blur. Existing email and verification evidence omits software keyboard and QuickType states.
- Scheduling uses a pushed date form and a switch list for participants. Figma shows a date overlay and an Add People sheet with selection checkmarks, contact search and New Person.
- All Meetings uses an inline search field. The authored prototype opens Search. The Upcoming and Earlier rows also differ in date badges and metadata layout.
- Meeting preparation bypasses Recording Notice. Processing omits authored transcript and speaker stages and goes straight to a simplified record. The Figma record includes a review banner, three segments and sharing controls.
- Actions, Search, Vidur, Profile, audio import and dark tab variants still need runtime captures. Their code shows partial paths. In Vidur, for example, tapping an evidence source opens a transcript excerpt, while the prototype’s first source links to the meeting record.

## Phase 1 frames

| Figma frame | Node | App evidence | Difference or verification gap |
|---|---|---|---|
| O1 · Onboarding · Record | [2479:77309](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-77309) | [01-onboarding-record](Screenshots/01-onboarding-record.png) | Continue passed. Skip and waveform-card tap unverified. Illustration and dark appearance differ. |
| O2 · Onboarding · Minutes | [2479:77329](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-77329) | [02-onboarding-minutes](Screenshots/02-onboarding-minutes.png) | Continue passed. Skip unverified. Illustration and dark appearance differ. |
| O3 · Onboarding · Vidur | [2479:77349](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-77349) | [03-onboarding-vidur](Screenshots/03-onboarding-vidur.png) | Get Started reached Welcome. Illustration differs. |
| O4 · Welcome | [2479:77377](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-77377) | [04-welcome-dark](Screenshots/04-welcome-dark.png), [05-welcome-light](Screenshots/05-welcome-light.png) | Email link passed. Guest and Apple not exercised. Icon and text are centered. Halo and blur differ. |
| O5 · Continue with Email | [2479:77464](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-77464) | [06-email-empty](Screenshots/06-email-empty.png), [07-email-populated](Screenshots/07-email-populated.png) | Empty state, valid address and Send Code tested. Simulator hardware keyboard suppressed the on-screen keyboard. |
| O6 · Verify email | [2479:77530](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-77530) | [08-verify-empty](Screenshots/08-verify-empty.png), [09-verify-invalid](Screenshots/09-verify-invalid.png), [10-verify-resent](Screenshots/10-verify-resent.png) | Disabled state, wrong code, resend and valid code tested. Native autofill presentation unverified. |
| A2 · Meetings home | [2479:75862](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-75862) | [11-meetings](Screenshots/11-meetings.png) | Up Next, See All and Create worked. Date tile routes, profile and toolbar not fully tested. |
| A3 · Create menu | [2479:75931](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-75931) | [12-create-menu](Screenshots/12-create-menu.png) | Menu and Schedule Meeting tested. Native iOS places menu items in reverse visual order. Import and new recording menu branches untested. |
| A4 · All meetings · Upcoming | [2479:80808](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-80808) | [23-all-meetings](Screenshots/23-all-meetings.png) | See All reached this screen. Row layout differs and search stays within the list. |
| A4a · All meetings · Earlier | [2479:80888](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-80888) | Source review | Earlier is selectable in code. No rendered evidence. |
| C1 · New meeting | [2479:76420](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-76420) | [13-new-meeting-empty](Screenshots/13-new-meeting-empty.png) | New Meeting opened. Empty save was visibly disabled. Native form spacing and header styling differ. |
| C3 · Date and time | [2479:76510](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-76510) | [16-meeting-date-time](Screenshots/16-meeting-date-time.png) | Date & Time opened. Native date fields use a pushed form instead of the Figma popover. |
| C4 · Add people | [2479:76564](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-76564) | [15-add-people](Screenshots/15-add-people.png) | Opened the people picker, toggled Maya, returned to the form. Native switches differ from the design. |
| C5 · Ready to schedule | [2479:76631](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-76631) | [14-new-meeting-populated](Screenshots/14-new-meeting-populated.png) | Title enabled save. Save was visible but Simulator automation did not expose it. Store save passed separately. |
| D1 · Prepare meeting | [2479:76761](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-76761) | [17-meeting-preparation](Screenshots/17-meeting-preparation.png) | Up Next and Start Recording worked. This mock skips the authored recording notice. |
| B2 · Recording | [2479:76006](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-76006) | [18-recording](Screenshots/18-recording.png) | Timer, pause, bookmark, resume and stop passed. Minimize, note, live-transcript toggle and Photos picker unverified. Notice, waveform motion and photo editor differ. |
| B3 · Finish recording | [2479:76068](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-76068) | [20-finish-confirmation](Screenshots/20-finish-confirmation.png) | Finish advanced to processing. Cancel was not exercised. Uses a native alert. |
| B2 · Recording · Paused · Bookmarked | [2501:13975](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2501-13975) | [19-recording-paused-bookmark](Screenshots/19-recording-paused-bookmark.png) | Pause and bookmark state captured. Remaining controls unverified. |
| E1 · Choose audio file | [2479:76810](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-76810) | Source review | Native audio-only Files picker. No fixture Files screenshot or simulator operation verified. |
| E2 · Import audio | [2479:76851](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-76851) | Source review | Import metadata form and replacement picker. Store tested; audio processing and file copying are simulated. |
| B4 · Writing minutes | [2479:76132](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-76132) | [21-meeting-after-finish](Screenshots/21-meeting-after-finish.png) | Progress reached the record. Speaker review is skipped and progress rows are reduced. |
| P1 · Meeting record · Minutes | [2479:80929](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-80929) | [22-record-ready](Screenshots/22-record-ready.png) | Processing opened the shared record. Segmented views, speaker review and sharing are pending. |
| B6e · Transcript | [2479:80519](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-80519) | Source review | Result opens an exact excerpt. Full transcript list, player, search and filters remain pending. |
| F1 · Actions | [2479:76889](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-76889) | Source review | Grouped list, filters and actions are wired. Simulator AX exposed the tab bar as one container. |
| F1a · Actions filter | [2479:80273](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-80273) | Source review | Native assignment picker and completion toggle are wired. |
| F2 · Action detail | [2479:76933](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-76933) | Source review | Edit, completion and mock reminder are wired. Evidence playback and designed reminder sheet differ. |
| F3 · New action | [2479:76969](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-76969) | Source review | Owner, due date, meeting and notes are editable. Popover choices use native pickers or pushed forms. |
| F1b · Actions · completed shown | [2676:17676](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2676-17676) | Source review | Completion list state is wired. Store completion and reopen passed. |
| G1 · Search | [2479:77008](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-77008) | Source review | Recent and browse lists are wired. Some browse destinations diverge from authored prototype links. |
| G2 · Search results | [2479:77056](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-77056) | Source review | Grouped local results by category. Store search passed. |
| Search · No results | [2479:67383](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-67383) | Source review | Native no-results state. No simulator evidence. |
| G3 · Vidur | [2479:77094](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-77094) | Source review | Prompt sheet, suggestions and free-form input are wired. Only the launch suggestion has an authored link in the inspected Figma frame. |
| G4 · Vidur answer | [2479:77139](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-77139) | Source review | Evidence-backed demo replies or no-evidence state. Source opens transcript; Figma links the first source to the meeting record. |
| H1 · Profile | [2479:77191](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-77191) | Source review | Profile still exposes only basic demo identity, counts and session exit. Design settings destinations are pending. |
| R5 · Couldn’t finish the minutes | [2662:16393](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2662-16393) | Source review | Source reviewed again. The mock shows a short-capture failure and retry. Figma shows a minutes failure after transcript and speaker stages and offers Open Transcript. Retry was tested in the store only. |
| D · A2 · Meetings home (dark) | [2665:17329](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2665-17329) | Source review | Semantic colors are used. Corresponding dark frame was reviewed from Figma only. |
| D · F1 · Actions (dark) | [2665:17670](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2665-17670) | Source review | Semantic colors. Dark Figma frame reviewed only. |
| D · G1 · Search (dark) | [2665:17869](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2665-17869) | Source review | Semantic colors. Dark Figma frame reviewed only. |

## Recovery prototype connections

The Figma Plugin API exposed these authored reactions. They describe the prototype. App-side gaps are listed below.

| State | Authored action and destination |
|---|---|
| Storage almost full | **Finish Recording** → [Writing minutes](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-76132). **Keep Recording** → [Recording](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-76006). Both use a 200 ms dissolve. |
| Recording notice | **Start Recording** → [Recording](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-76006). Cancel follows the back action. |
| Paused for a call | **Resume** → [Recording](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-76006). |
| Microphone changed | **OK** → [Recording](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-76006). |
| No sound detected | **Check Mic** → [Microphone check](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-70026). |
| Low battery | **Keep Recording** → [Recording](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-76006). **Finish Now** → [Writing minutes](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-76132). |
| Very short recording | **Keep as Voice Note** and **Delete Recording** → [Meetings](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-75862). **Keep Recording** → [Recording](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-76006). |
| Saved after app closed | **Write Minutes** → [Writing minutes](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-76132). **Continue Recording** → [Recording](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-76006). **Delete Recording** → [Meetings](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-75862). |
| Couldn’t finish minutes | **Try Again** → [Writing minutes](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-76132). **Open Transcript** → [Transcript with unclear passages](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2662-16533). |
| Transcript with unclear passages | Timestamp rows open the [audio player](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-75095). The toolbar has separate transcript search and filter reactions. |
| Vidur couldn’t find it | Close follows the back action. The two visible suggestions link to [Search](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-77008) and [Vidur](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2479-77094). |

## Recording recovery frames

| Figma frame | Node | App coverage |
|---|---|---|
| R7 · Recording notice | [2661:16257](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2661-16257) | Missing. Preparation opens recording directly. |
| R1 · Paused for a call | [2661:16301](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2661-16301) | Manual pause exists. Phone-call interruption and automatic resume are missing. |
| R9 · Microphone changed | [2661:16385](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2661-16385) | AirPods-to-iPhone microphone switch and acknowledgment are missing. |
| R11 · No sound detected | [2661:16469](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2661-16469) | No-input detection and Check Mic recovery are missing. |
| R2 · Low battery | [2661:16554](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2661-16554) | Low-battery warning and checkpointed finish are missing. |
| R3 · Storage almost full | [2661:16640](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2661-16640) | Selected alert 2661:16718. Figma shows stacked Finish Recording and Keep Recording. The mock has no low-storage alert or simulated safe-stop path. |
| R10 · Very short recording | [2661:16726](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2661-16726) | Figma shows Keep as Voice Note, Delete Recording and Keep Recording. The mock instead fails during minutes processing for a short demo capture. |
| R4 · Recording saved after the app closed | [2662:16380](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2662-16380) | Recovery after app closure, Write Minutes, Continue Recording and Delete Recording are missing. The demo is in memory. |
| R5 · Couldn’t finish the minutes | [2662:16393](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2662-16393) | Source reviewed again. The mock shows a short-capture failure and retry. Figma shows a minutes failure after transcript and speaker stages and offers Open Transcript. Retry was tested in the store only. |
| R6 · Transcript · unclear passages | [2662:16533](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2662-16533) | Transcript uncertainty UI and playback controls for unclear sections are missing. |
| R8 · Vidur couldn’t find it | [2662:16613](https://www.figma.com/design/Tar6q6zhuhMDIOBlSKzkdI/Manent?node-id=2662-16613) | The demo shows a generic no-evidence response. The designed fallback and suggestion layout are missing. |

See [the screenshot comparison](UI_COMPARISON.md) and [the full tracker](../../UI_TRACKER.md).

## Profile landing correction

The temporary demo-session list was replaced with the Figma Profile hierarchy, including the photo and account entry, name and title, statistics, and grouped settings. Counts use the current demo data. The edit and account routes are connected. Several nested settings are visible references pending implementation. The updated build ran on iPhone 17 Pro, but simulator automation could not activate the Profile toolbar button, so the visual and interaction statuses remain unverified.
