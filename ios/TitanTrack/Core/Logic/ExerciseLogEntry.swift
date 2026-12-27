import Foundation

/// What was done for one exercise in one past workout.
nonisolated struct ExerciseLogEntry: Equatable, Identifiable, Sendable {
    /// The workout's ID.
    let id: String
    let date: Date
    let workoutName: String
    /// Ticked sets with reps, without warm-ups.
    let sets: [WorkoutSet]
    let warmups: [WorkoutSet]
    let missedCount: Int
    /// Sets that were planned but never ticked.
    let openCount: Int
    let isDeload: Bool

    init(session: WorkoutSession, exercise: LoggedExercise) {
        id = session.id
        date = session.startDate
        workoutName = session.name
        sets = exercise.sets.filter(\.isWorking)
        warmups = exercise.sets.filter { $0.isWarmup && $0.completed && $0.reps > 0 }
        missedCount = exercise.workSets.count { $0.isWorking == false && ($0.isMissed || $0.completed) }
        openCount = exercise.workSets.count(where: \.isOpen)
        isDeload = session.isDeload
    }

    var topWeight: Double { sets.map(\.weight).max() ?? 0 }

    /// The sets done at the heaviest weight of the day.
    var topSets: [WorkoutSet] { sets.filter { $0.weight == topWeight } }

    var bestOneRepMax: Double { sets.map(\.oneRepMax).max() ?? 0 }

    var mostReps: Int { sets.map(\.reps).max() ?? 0 }

    var volume: Double { sets.reduce(0) { $0 + $1.weight * Double($1.reps) } }
}
