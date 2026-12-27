import Foundation

/// Why the exercise picker is open in the routine editor.
enum RoutinePicker: Identifiable {
    case add
    case backup(for: TemplateExercise)

    var id: String {
        switch self {
        case .add: "add"
        case .backup(let exercise): "backup-\(exercise.id)"
        }
    }
}
