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

#Preview {
    @Previewable @State var start = DemoData.now
    @Previewable @State var end = DemoData.now.addingTimeInterval(3600)
    Form {
        ScheduleDatePicker(start: $start, end: $end)
    }
}
