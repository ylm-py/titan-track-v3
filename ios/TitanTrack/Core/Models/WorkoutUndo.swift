import Foundation

/// What was just deleted from the workout, and where it was.
nonisolated enum WorkoutUndo: Equatable, Sendable {
    case set(WorkoutSet, index: Int, exerciseID: LoggedExercise.ID)
    case exercise(LoggedExercise, index: Int)

    var message: String {
        switch self {
        case .set(let set, _, _): set.isWarmup ? "Warm-up deleted" : "Set deleted"
        case .exercise(let exercise, _): "\(exercise.displayName.plainExerciseName) removed"
        }
    }
}
