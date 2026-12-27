import Foundation

/// The starting date and length of a workout logged afterwards. Both can be changed.
nonisolated enum PastWorkout {
    /// The usual time of day: the one of the newest workout, or 18:00. Never in the future.
    static func start(on day: Date, history: [WorkoutSession], now: Date = .now, calendar: Calendar = .current) -> Date {
        let usual = history.map(\.startDate).max().map { calendar.dateComponents([.hour, .minute], from: $0) }
        let start = calendar.date(bySettingHour: usual?.hour ?? 18, minute: usual?.minute ?? 0, second: 0, of: day) ?? day
        return min(start, now)
    }

    /// As long as the last workout with that name, or an hour.
    static func duration(of name: String, history: [WorkoutSession]) -> Int {
        history
            .filter { $0.name == name && $0.durationMinutes > 0 }
            .max { $0.startDate < $1.startDate }?
            .durationMinutes ?? 60
    }
}
