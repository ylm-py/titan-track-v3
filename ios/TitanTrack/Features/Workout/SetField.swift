import Foundation

/// Which text field has the keyboard.
enum SetField: Hashable {
    case weight(WorkoutSet.ID)
    case reps(WorkoutSet.ID)
}
