import Foundation

/// Opens the page of one exercise. The name and muscle group are for exercises that are no
/// longer in the catalog.
struct ExerciseRoute: Hashable, Identifiable {
    let id: String
    let name: String
    let muscleGroup: String?

    init(_ exercise: LoggedExercise) {
        id = exercise.exerciseId
        name = exercise.displayName
        muscleGroup = exercise.muscleGroup
    }
}
