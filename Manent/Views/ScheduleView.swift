import SwiftUI
import UniformTypeIdentifiers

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

#Preview {
    ScheduleView()
        .environment(ManentStore())
}
