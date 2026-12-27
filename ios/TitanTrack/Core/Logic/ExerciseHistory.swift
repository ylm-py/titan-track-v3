import Foundation

/// Every past workout with one exercise, and the records in them. Mirrors
/// `utils/exerciseHistory.ts` on the web.
nonisolated struct ExerciseHistory: Equatable, Sendable {
    /// Newest first. Workouts where no set counted are left out.
    let entries: [ExerciseLogEntry]

    /// - Parameter date: leaves out later workouts, for a workout logged afterwards.
    init(exerciseID: String, sessions: [WorkoutSession], excluding sessionID: String? = nil, before date: Date? = nil) {
        entries = sessions
            .filter { session in session.id != sessionID && (date.map { session.startDate < $0 } ?? true) }
            .compactMap { session in
                session.exercises
                    .first { $0.exerciseId == exerciseID && $0.sets.contains(where: \.isWorking) }
                    .map { ExerciseLogEntry(session: session, exercise: $0) }
            }
            .sorted { $0.date > $1.date }
    }

    /// The workout to start from: the newest one, but not one from a deload week when there
    /// is another.
    var last: ExerciseLogEntry? {
        entries.first { $0.isDeload == false } ?? entries.first
    }

    /// The most weight, then the most reps with it. The first day it was done wins a tie.
    var heaviest: ExerciseRecord? {
        best { ($0.weight, Double($0.reps)) }
    }

    /// The set with the best estimated one-rep max.
    var strongest: ExerciseRecord? {
        best { ($0.oneRepMax, 0) }
    }

    var mostReps: ExerciseRecord? {
        best { (Double($0.reps), $0.weight) }
    }

    /// Pull-ups without a belt, crunches: no weight was ever logged, so progress is in reps.
    var isBodyweightOnly: Bool {
        entries.allSatisfy { $0.topWeight == 0 }
    }

    /// True when `set` beats every past set. The first workout has nothing to beat.
    func isRecord(_ set: WorkoutSet) -> Bool {
        guard set.isWorking, let strongest, strongest.set.oneRepMax > 0 else { return false }
        return set.oneRepMax > strongest.set.oneRepMax + 0.001
    }

    private func best(by score: (WorkoutSet) -> (Double, Double)) -> ExerciseRecord? {
        let records = entries.reversed().flatMap { entry in
            entry.sets.map { ExerciseRecord(set: $0, date: entry.date) }
        }
        guard var best = records.first else { return nil }
        for record in records.dropFirst() where score(record.set) > score(best.set) {
            best = record
        }
        return best
    }
}
