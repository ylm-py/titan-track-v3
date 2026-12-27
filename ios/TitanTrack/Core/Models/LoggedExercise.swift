import Foundation

/// An exercise inside a workout session. Matches `LoggedExercise` in the web app.
nonisolated struct LoggedExercise: Codable, Equatable, Identifiable, Sendable {
    var id: String
    var exerciseId: String
    var name: String?
    var muscleGroup: String?
    var sets: [WorkoutSet]
    var target: ExerciseTarget?
    /// What to swap to when the machine is taken, or the planned exercise after swapping.
    /// Only while the workout is running.
    var backup: BackupExercise?
    var isBackup: Bool?

    init(
        id: String = RecordID.make("le"),
        exerciseId: String,
        name: String?,
        muscleGroup: String?,
        sets: [WorkoutSet],
        target: ExerciseTarget? = nil,
        backup: BackupExercise? = nil
    ) {
        self.id = id
        self.exerciseId = exerciseId
        self.name = name
        self.muscleGroup = muscleGroup
        self.sets = sets
        self.target = target
        self.backup = backup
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
