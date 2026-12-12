import Foundation

/// Everything the user can do to one exercise during a workout.
enum ExerciseAction {
    case moveUp
    case moveDown
    case swap
    case remove
    case addSet
    case removeSet(WorkoutSet.ID)
    case toggleSet(WorkoutSet.ID)
    case edit(WorkoutSet.ID, reps: Int, weight: Double)
}
