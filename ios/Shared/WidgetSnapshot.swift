import Foundation

/// What the home screen widget needs, written by the app into the App Group.
/// It holds the whole week, so the widget is right after midnight even when the
/// app has not run since.
nonisolated struct WidgetSnapshot: Codable, Equatable, Sendable {
    nonisolated struct PlannedDay: Codable, Equatable, Sendable {
        /// 0 = Sunday … 6 = Saturday.
        var weekday: Int
        var routineName: String?
        var exerciseNames: [String]
    }

    nonisolated struct FinishedWorkout: Codable, Equatable, Sendable {
        var name: String
        var date: Date
        var workingSets: Int
        var durationMinutes: Int
    }

    nonisolated struct ActiveWorkout: Codable, Equatable, Sendable {
        var name: String
        var startedAt: Date
    }

    var days: [PlannedDay]
    /// Days that differ from the weekly plan, by `DayKey`.
    var changes: [String: PlannedDay]?
    var lastWorkout: FinishedWorkout?
    var activeWorkout: ActiveWorkout?

    static let empty = WidgetSnapshot(days: [], lastWorkout: nil, activeWorkout: nil)

    func plannedDay(for date: Date, calendar: Calendar = .current) -> PlannedDay? {
        if let change = changes?[DayKey.make(date, calendar: calendar)] { return change }
        let weekday = calendar.component(.weekday, from: date) - 1
        return days.first { $0.weekday == weekday }
    }

    func isDone(on date: Date, calendar: Calendar = .current) -> Bool {
        guard let lastWorkout else { return false }
        return calendar.isDate(lastWorkout.date, inSameDayAs: date)
    }
}
