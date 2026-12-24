import Foundation

/// Everything the user can do to one exercise during a workout.
enum ExerciseAction {
    case moveUp
    case moveDown
    case swap
    case remove
    case showDetails
    case addSet
    case addWarmup
    case toggleWarmup(WorkoutSet.ID)
    case apply(WeightSuggestion)
    case removeSet(WorkoutSet.ID)
    case toggleSet(WorkoutSet.ID)
    case edit(WorkoutSet.ID, reps: Int, weight: Double)
}
