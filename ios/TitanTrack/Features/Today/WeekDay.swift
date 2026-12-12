import Foundation

/// One day in the week strip.
struct WeekDay: Identifiable, Equatable {
    var date: Date
    var isPlanned: Bool
    var isDone: Bool
    var isToday: Bool

    var id: Date { date }

    /// The seven days of the current week, starting on the locale's first weekday.
    static func currentWeek(
        program: Program?,
        templates: [WorkoutTemplate],
        history: [WorkoutSession],
        now: Date = .now,
        calendar: Calendar = .current
    ) -> [WeekDay] {
        guard let interval = calendar.dateInterval(of: .weekOfYear, for: now) else { return [] }
        return (0..<7).compactMap { offset in
            guard let date = calendar.date(byAdding: .day, value: offset, to: interval.start) else { return nil }
            let weekday = WorkoutHistory.weekday(of: date, calendar: calendar)
            let templateID = program?.day(for: weekday)?.templateId
            return WeekDay(
                date: date,
                isPlanned: templates.contains { $0.id == templateID },
                isDone: history.contains { calendar.isDate($0.startDate, inSameDayAs: date) },
                isToday: calendar.isDate(date, inSameDayAs: now)
            )
        }
    }
}
