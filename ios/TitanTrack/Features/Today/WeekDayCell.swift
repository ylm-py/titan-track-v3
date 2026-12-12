import SwiftUI

struct WeekDayCell: View {
    let day: WeekDay

    var body: some View {
        VStack(spacing: 6) {
            Text(day.date.formatted(.dateTime.weekday(.narrow)))
                .font(.footnote)
                .foregroundStyle(day.isToday ? .primary : .secondary)
                .bold(day.isToday)
            Image(systemName: symbol)
                .foregroundStyle(day.isDone ? AnyShapeStyle(.green) : day.isPlanned ? AnyShapeStyle(.tint) : AnyShapeStyle(.tertiary))
                .font(.title3)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityText)
    }

    private var symbol: String {
        if day.isDone { "checkmark.circle.fill" } else if day.isPlanned { "dumbbell.fill" } else { "circle.dotted" }
    }

    private var accessibilityText: String {
        let name = day.date.formatted(.dateTime.weekday(.wide))
        if day.isDone { return "\(name), trained" }
        return day.isPlanned ? "\(name), training day" : "\(name), rest"
    }
}
