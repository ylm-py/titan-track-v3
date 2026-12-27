import Foundation

/// Read-only questions about past workouts.
nonisolated enum WorkoutHistory {
    /// The workout logged today (local calendar day), if any.
    static func todaysWorkout(in history: [WorkoutSession], now: Date = .now, calendar: Calendar = .current) -> WorkoutSession? {
        history.first { calendar.isDate($0.startDate, inSameDayAs: now) }
    }

    /// The working sets from the most recent workout that had this exercise.
    static func lastSets(for exerciseID: String, in history: [WorkoutSession], excluding sessionID: String? = nil) -> [WorkoutSet] {
        ExerciseHistory(exerciseID: exerciseID, sessions: history, excluding: sessionID).last?.sets ?? []
    }

    /// Each exercise with at least one set that counted, the most recently trained first.
    static func loggedExercises(in history: [WorkoutSession]) -> [LoggedExercise] {
        var seen: Set<String> = []
        return history
            .map { (date: $0.startDate, exercises: $0.exercises) }
            .sorted { $0.date > $1.date }
            .flatMap(\.exercises)
            .filter { $0.sets.contains(where: \.isWorking) && seen.insert($0.exerciseId).inserted }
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

    /// The newest workout with that name, which is how a workout remembers its routine.
    static func last(named name: String, in history: [WorkoutSession]) -> WorkoutSession? {
        history.filter { $0.name == name }.max { $0.startDate < $1.startDate }
    }
}
