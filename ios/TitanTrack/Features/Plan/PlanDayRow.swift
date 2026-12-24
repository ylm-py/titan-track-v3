import SwiftUI

/// One weekday: short name and a menu to pick its routine or a rest day.
struct PlanDayRow: View {
    @Environment(ExerciseCatalog.self) private var catalog
    let day: ProgramDay
    let templates: [WorkoutTemplate]
    let onChange: (String?, Int) -> Void

    var body: some View {
        let isToday = WorkoutHistory.weekday(of: .now) == day.weekday
        let routine = templates.first { $0.id == day.templateId }
        HStack(spacing: 12) {
            Text(Calendar.current.shortWeekdaySymbols[day.weekday].uppercased())
                .font(AppFont.display(15, .bold, relativeTo: .subheadline))
                .foregroundStyle(isToday ? Color.brand : Color.ink)
                .frame(width: 44, alignment: .leading)
            BodyMapPair(levels: routine.map { catalog.load(of: $0).relativeLevels } ?? [:], height: 48)
                .opacity(routine == nil ? 0.5 : 1)
            Menu {
                Button("Rest", systemImage: "moon", action: setRest)
                ForEach(templates) { template in
                    Button(template.name) { onChange(template.id, day.weekday) }
                }
            } label: {
                HStack {
                    Text(routine?.name ?? "Rest")
                        .font(AppFont.body(15, relativeTo: .subheadline))
                        .foregroundStyle(routine == nil ? Color.muted : Color.ink)
                        .lineLimit(1)
                    Spacer()
                    Image(systemName: "chevron.up.chevron.down")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(Color.faint)
                }
                .padding(.horizontal, 12)
                .frame(minHeight: 40)
                .background(Color.canvas, in: .rect(cornerRadius: Theme.smallCornerRadius))
                .overlay {
                    RoundedRectangle(cornerRadius: Theme.smallCornerRadius).strokeBorder(Color.line, lineWidth: 1)
                }
            }
            .accessibilityLabel("\(Calendar.current.weekdaySymbols[day.weekday]): \(routine?.name ?? "Rest")")
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(isToday ? Color.brand.opacity(0.05) : Color.surface, in: .rect(cornerRadius: Theme.mediumCornerRadius))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.mediumCornerRadius)
                .strokeBorder(isToday ? Color.brand.opacity(0.6) : Color.line, lineWidth: 1)
        }
    }

    private func setRest() {
        onChange(nil, day.weekday)
    }
}
