import Foundation

/// An exercise inside a workout session. Matches `LoggedExercise` in the web app.
nonisolated struct LoggedExercise: Codable, Equatable, Identifiable, Sendable {
    var id: String
    var exerciseId: String
    var name: String?
    var muscleGroup: String?
    var sets: [WorkoutSet]
    var target: ExerciseTarget?

    init(
        id: String = RecordID.make("le"),
        exerciseId: String,
        name: String?,
        muscleGroup: String?,
        sets: [WorkoutSet],
        target: ExerciseTarget? = nil
    ) {
        self.id = id
        self.exerciseId = exerciseId
        self.name = name
        self.muscleGroup = muscleGroup
        self.sets = sets
        self.target = target
    }

    var displayName: String { name ?? "Exercise \(exerciseId)" }

    /// The sets that are not warm-ups, done or not. This is the "4" in "4 × 5–7".
    var workSets: [WorkoutSet] { sets.filter { $0.isWarmup == false } }

    /// The set to do next. A skipped warm-up stops counting once a real set is ticked.
    var nextSet: WorkoutSet? {
        let hasStarted = sets.contains(where: \.isWorking)
        return sets.first { $0.isOpen && (hasStarted == false || $0.isWarmup == false) }
    }
}
