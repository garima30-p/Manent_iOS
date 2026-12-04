# Navigation and screen presentations

`App/MainTabs.swift` owns tab selection and the independent stack paths. `Navigation/AppRoute.swift` defines the routes, and `Navigation/AppDestinations.swift` registers the corresponding views. Screen files retain their local sheet, alert and cover state.

```mermaid
flowchart TD
    launch["ManentApp"] --> root{"AppRootView"}
    root -->|"Onboarding incomplete"| onboard["Onboarding"]
    onboard -->|"Skip or Get Started"| welcome["Welcome"]
    root -->|"Onboarding already completed"| welcome
    welcome -->|"Continue with Email"| email["Email"]
    email -->|"Send Code"| code["Verify Email"]
    code -->|"Valid demo code"| tabs["MainTabs"]
    welcome -->|"Apple or Not Now"| tabs
    tabs --> meetings["Meetings"]
    tabs --> actions["Actions"]
    tabs --> search["Search"]
    meetings -->|"Create > Schedule Meeting"| schedule["Schedule sheet"]
    schedule -->|"Date or Add People"| pickers["Popover or people sheet"]
    meetings -->|"Meeting link"| detail["MeetingDetailView"]
    detail -->|"Scheduled state"| prep["Preparation"]
    prep -->|"Start Recording"| notice["Recording Notice"]
    notice -->|"Start selected and sheet dismissed"| capture["Recording full screen"]
    capture -->|"Finish or Finish Recording"| process["Writing Minutes"]
    process -->|"Failure"| failure["Try Again or Open Transcript"]
    failure -->|"Retry"| process
    process -->|"Speaker review pending"| speakers["Who said what?"]
    speakers -->|"Done"| record["Meeting record"]
    record -->|"Share Minutes"| share["Send Minutes To"]
    search -->|"Matched UUID"| detail
    search -->|"Action or transcript match"| result["Action detail or transcript excerpt"]
    meetings -->|"Avatar"| profile["Profile"]
    actions -->|"Avatar"| profile
    search -->|"Avatar"| profile
    profile -->|"Avatar inside Profile"| account["Account"]
    account -->|"Confirm Sign Out"| welcome
```

## Route mechanics

`AppRoute` has `meeting(UUID)`, `action(UUID)`, `transcript(UUID, UUID)` in meeting/segment order, and `profile`. `MainTabs` defines Meetings, Actions and Search and creates separate `[AppRoute]` path state. `appDestinations()` maps these cases to MeetingDetailView, ActionDetailView, TranscriptDetailView and ProfileView. Changing a selected tab does not intentionally clear the other paths. Value-based links carry IDs. Closure-based NavigationLinks and other presentation flags also exist and do not all write to the same path array.

| From and trigger | Mechanism | Destination and return |
|---|---|---|
| AppRootView account/onboarding changes | Conditional body, not a push | Onboarding, Welcome or MainTabs. State changes replace the root branch. |
| Onboarding Continue | Local page state in a page-style TabView | Next illustration. Skip or last-page Get Started writes onboarding completion. |
| Welcome Email | NavigationLink in Welcome stack | EmailEntryView. Back returns to Welcome. |
| Email Send Code | accepted request sets requestedEmail, `navigationDestination(item:)` | VerifyEmailView. Back returns to email. Successful verification replaces root; resend stays in place. |
| Meetings Up Next, upcoming or recent rows | AppRoute.meeting | MeetingDetailView. Scheduled → preparation, unfinished job → DemoProcessingView, eligible pending review → SpeakerReviewView, otherwise MeetingRecordView. Unknown ID shows unavailable. |
| Meetings See All | fullScreenCover(item:) | AllMeetingsView with local Upcoming/Earlier segment and its own navigation stack. Back dismisses. Search dismisses and changes main tab; rows push meetings. |
| Meetings Create → Schedule | Sheet | ScheduleView. Cancel dismisses drafts; validated Save dismisses after store write. |
| Schedule Date | Popover, compact adaptation preserved | ScheduleDatePicker mutates bound draft; popover dismissal does not independently save meeting. |
| Schedule Add People | Sheet with NavigationStack | SchedulePeoplePicker, local selection. Done copies IDs then dismisses. New Person nests a sheet; new contact can exist even if enclosing draft is canceled. |
| Schedule Agenda | NavigationLink | Text editing form bound to draft; back returns to form. |
| Meeting prep Edit / More → Edit Meeting | Sheet | ScheduleView initialized with existing meeting/people/agenda. |
| Meeting prep open action | AppRoute.action | ActionDetailView for prior meeting action. |
| Meetings New Recording / prep Start Recording | Sheet unless already recording or skips flag | RecordingNoticeView. Close dismisses. Start saves preference and invokes callback; presenter starts capture after sheet dismisses. |
| Meetings capture banner / notice start | fullScreenCover | DemoCaptureView. Minimize dismisses cover and keeps store session. Note entry is inline. PhotosPicker is system UI. |
| Recording stop | Alert | Cancel stays in capture. Finish saves and dismisses; host presents new meeting by returned ID or current meeting reloads. |
| Debug issue menu | View overlay keyed by session issue | Recovery buttons clear/resume, finish, voice note or discard. Check Mic presents fullScreenCover. Failure option arms job and uses standard finish alert. |
| Meetings Import Audio | System fileImporter → sheet(item:) | DemoImportView for chosen filename. Replace reopens picker. Cancel dismisses. Save schedules processing through returned meeting ID. |
| Processing Next → Name the last voice | NavigationLink | SpeakerReviewView. Done marks completed. A direct pending-review branch changes in place to record; explicit Next path dismisses the pushed speaker view. |
| Processing failed Try Again / Open Transcript | Store action / NavigationLink | Retry restarts local task. Transcript pushes MeetingTranscriptView. |
| Speaker play / chooser | Synthesizer and Menu | No navigation for playback or existing contact. Someone else presents NewDemoPersonView sheet. Remember voices is confirmationDialog. |
| Record tabs / Review | Picker selection | Switches content in place. Review selects related Actions or Decisions. |
| Record People / Vidur | Sheets | People list or VidurPreview. Dismiss returns to same record. |
| Record Share Minutes / Continue Without Sharing | Sheet / alert | DemoMinutesSharingView then local Send confirmation and optional add person; Keep Private stays in record. |
| Record More | Menu opening sheets or alert | Meeting Details, Schedule Follow-Up, Show Transcript, Edit Minutes, Formal Minutes. Delete Meeting confirms soft cancel then dismisses record. |
| Record Add action / Add decision | Sheets | ActionEditor or MeetingDecisionEditor. Saving adds store record then dismisses. |
| Record action / decision card | AppRoute.action / NavigationLink | ActionDetailView or decision detail list. Mark Reviewed mutates in place. |
| Record evidence or full transcript row | Sheet(item:) | DemoEvidencePlayer for existing evidence. Transcript filters/search remain local. |
| Actions filters / row completion | Menu or local control/alert | Updates list group state; delegated completion can prompt. Row link is separate from completion. |
| Actions Add, detail Edit, reminder | Sheet / sheet / confirmationDialog | ActionEditor add or edit. Confirm reminder records demo ID. |
| Actions detail meeting/evidence | AppRoute link | MeetingDetailView or TranscriptDetailView. |
| Search browse | Closure link | Lists for decisions, actions, transcripts, series and people with related UUID links. Search results route by target. |
| Search recent/filter | Local state | Selects query or narrows groups. Some result taps update store recent query. |
| Meetings/Actions/record Vidur | Sheet | Local question, result or no-evidence state. Source links to meeting; related action links to action. |
| App toolbar avatar | AppRoute.profile | ProfileView. Edit button or Name and Title pushes editor; avatar pushes Account. |
| Profile settings | Menus, switches or NavigationLink | Format/quality picker, retention/speaker toggle; organization, language, recording list and mock integration preference forms. Static pending rows have no route. |
| Profile Account → Sign Out | Alert | On confirm store resets demo and root shows Welcome. Cancel does nothing. |

The account, recording, people and record branches contain conditional or nested presentations. A model or named Figma screen listed elsewhere does not establish a route unless a view or handler in this table backs it.
