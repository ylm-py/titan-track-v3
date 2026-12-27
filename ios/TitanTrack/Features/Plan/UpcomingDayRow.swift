import SwiftUI

/// One date with its routine and a menu to move, change or skip it.
struct UpcomingDayRow: View {
    @Environment(ExerciseCatalog.self) private var catalog
    let date: Date
    let dates: [Date]
    let program: Program
    let templates: [WorkoutTemplate]
    /// A workout was already logged that day.
    let isDone: Bool
    let onChange: ((inout Program) -> Void) -> Void

    var body: some View {
        let routine = routine(on: date)
        let isToday = Calendar.current.isDateInToday(date)
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 0) {
                Text(isToday ? "TODAY" : date.formatted(.dateTime.weekday(.abbreviated)).uppercased())
                    .font(AppFont.display(15, .bold, relativeTo: .subheadline))
                    .foregroundStyle(isToday ? Color.brand : Color.ink)
                Text(date.formatted(.dateTime.day().month(.abbreviated)))
                    .font(AppFont.body(12, relativeTo: .caption))
                    .foregroundStyle(Color.muted)
            }
            .frame(width: 54, alignment: .leading)
            BodyMapPair(levels: routine.map { catalog.load(of: $0).relativeLevels } ?? [:], height: 48)
                .opacity(routine == nil ? 0.5 : 1)
            VStack(alignment: .leading, spacing: 2) {
                Text(routine?.name ?? "Rest")
                    .font(AppFont.body(15, routine == nil ? .regular : .semibold, relativeTo: .subheadline))
                    .foregroundStyle(routine == nil ? Color.muted : Color.ink)
                    .lineLimit(2)
                if let note {
                    Text(note)
                        .font(AppFont.body(12, relativeTo: .caption))
                        .foregroundStyle(Color.brand)
                        .lineLimit(1)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if isDone {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 20))
                    .foregroundStyle(Color.ok)
                    .frame(width: 44, height: 44)
                    .accessibilityLabel("Workout done")
            } else {
                Menu {
                    options(for: routine)
                } label: {
                    Image(systemName: "ellipsis")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(Color.muted)
                        .frame(width: 44, height: 44)
                        .contentShape(.rect)
                }
                .accessibilityLabel("Change \(name(of: date))")
            }
        }
        .padding(.leading, 12)
        .padding(.trailing, 4)
        .padding(.vertical, 8)
        .background(isToday ? Color.brand.opacity(0.05) : Color.surface, in: .rect(cornerRadius: Theme.mediumCornerRadius))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.mediumCornerRadius)
                .strokeBorder(isToday ? Color.brand.opacity(0.6) : Color.line, lineWidth: 1)
        }
    }

    @ViewBuilder
    private func options(for routine: WorkoutTemplate?) -> some View {
        if routine != nil {
            Menu("Move to", systemImage: "arrow.right") {
                ForEach(dates.filter { $0 != date }, id: \.self) { other in
                    Button(moveTitle(for: other)) {
                        onChange { $0.move(from: date, to: other) }
                    }
                }
            }
        }
        Menu(routine == nil ? "Add a session" : "Change to", systemImage: routine == nil ? "plus" : "arrow.triangle.2.circlepath") {
            ForEach(templates.filter { $0.id != routine?.id }) { template in
                Button(template.name) {
                    onChange { $0.set(template.id, on: date) }
                }
            }
        }
        if routine != nil {
            Button("Skip this session", systemImage: "moon") {
                onChange { $0.set(nil, on: date) }
            }
        }
        if program.change(on: date) != nil {
            Button("Back to the weekly plan", systemImage: "arrow.uturn.backward") {
                onChange { $0.set($0.weeklyTemplateID(on: date), on: date) }
            }
        }
    }

    private func routine(on date: Date) -> WorkoutTemplate? {
        let id = program.templateID(on: date)
        return templates.first { $0.id == id }
    }

    /// "Plan: Upper A" on a changed day, and the deload week.
    private var note: String? {
        var parts: [String] = []
        if program.change(on: date) != nil {
            let planned = templates.first { $0.id == program.weeklyTemplateID(on: date) }
            parts.append("Plan: \(planned?.name ?? "Rest")")
        }
        if program.isDeload(on: date), routine(on: date) != nil { parts.append("Deload") }
        return parts.isEmpty ? nil : parts.joined(separator: " · ")
    }

    private func name(of date: Date) -> String {
        date.formatted(.dateTime.weekday(.wide).day().month(.abbreviated))
    }

    private func moveTitle(for other: Date) -> String {
        guard let routine = routine(on: other) else { return name(of: other) }
        return "\(name(of: other)), trade with \(routine.name)"
    }
}
