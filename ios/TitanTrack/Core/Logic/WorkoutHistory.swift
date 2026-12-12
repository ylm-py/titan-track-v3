import Foundation

/// Read-only questions about past workouts.
nonisolated enum WorkoutHistory {
    /// The workout logged today (local calendar day), if any.
    static func todaysWorkout(in history: [WorkoutSession], now: Date = .now, calendar: Calendar = .current) -> WorkoutSession? {
        history.first { calendar.isDate($0.startDate, inSameDayAs: now) }
    }

    /// The working sets from the most recent workout that had this exercise.
    static func lastSets(for exerciseID: String, in history: [WorkoutSession], excluding sessionID: String? = nil) -> [WorkoutSet] {
        let sessions = history
            .filter { $0.id != sessionID }
            .sorted { $0.startDate > $1.startDate }
        for session in sessions {
            for exercise in session.exercises where exercise.exerciseId == exerciseID {
                let working = exercise.sets.filter(\.isWorking)
                if working.isEmpty == false { return working }
            }
        }
        return []
    }

    /// Workouts in the 7 days ending today.
    static func workoutsThisWeek(in history: [WorkoutSession], now: Date = .now, calendar: Calendar = .current) -> Int {
        guard let start = calendar.date(byAdding: .day, value: -6, to: calendar.startOfDay(for: now)) else { return 0 }
        return history.count { $0.startDate >= start }
    }

    /// JavaScript weekday (0 = Sunday) for a date, as used by the plan.
    static func weekday(of date: Date, calendar: Calendar = .current) -> Int {
        calendar.component(.weekday, from: date) - 1
    }
}
