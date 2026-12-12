import Foundation

/// Why the exercise picker is open.
enum ExercisePickerMode: Identifiable, Hashable {
    case add
    case replace(LoggedExercise.ID)

    var id: String {
        switch self {
        case .add: "add"
        case .replace(let id): "replace-\(id)"
        }
    }

    var title: String {
        switch self {
        case .add: "Add exercise"
        case .replace: "Swap exercise"
        }
    }
}
