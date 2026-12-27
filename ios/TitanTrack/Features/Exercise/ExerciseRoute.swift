import Foundation

/// Opens the page of one exercise. The name and muscle group are for exercises that are no
/// longer in the catalog.
struct ExerciseRoute: Hashable, Identifiable {
    let id: String
    let name: String
    let muscleGroup: String?
    /// From a routine the question is "what is this exercise?", from the logs it is "how strong am I?".
    let showsGuideFirst: Bool

    init(_ exercise: LoggedExercise) {
        id = exercise.exerciseId
        name = exercise.displayName
        muscleGroup = exercise.muscleGroup
        showsGuideFirst = false
    }

    init(_ exercise: TemplateExercise) {
        id = exercise.exerciseId
        name = exercise.name
        muscleGroup = exercise.muscleGroup
        showsGuideFirst = true
    }
}
