import SwiftUI

/// One weekday with a menu to pick its routine or a rest day.
struct PlanDayRow: View {
    let day: ProgramDay
    let templates: [WorkoutTemplate]
    let onChange: (String?, Int) -> Void

    var body: some View {
        let isToday = WorkoutHistory.weekday(of: .now) == day.weekday
        let routine = templates.first { $0.id == day.templateId }
        LabeledContent {
            Menu(routine?.name ?? "Rest") {
                Button("Rest", systemImage: "bed.double", action: setRest)
                ForEach(templates) { template in
                    Button(template.name) { onChange(template.id, day.weekday) }
                }
            }
            .foregroundStyle(routine == nil ? .secondary : .primary)
        } label: {
            Text(Calendar.current.weekdaySymbols[day.weekday])
                .bold(isToday)
            if isToday {
                Text("Today")
            }
        }
    }

    private func setRest() {
        onChange(nil, day.weekday)
    }
}
