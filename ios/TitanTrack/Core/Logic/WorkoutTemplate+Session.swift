import Foundation

nonisolated extension WorkoutTemplate {
    /// A routine from a workout, keeping its exercises, set counts and targets.
    static func from(_ session: WorkoutSession, named name: String) -> WorkoutTemplate {
        WorkoutTemplate(
            name: name,
            exercises: session.exercises.map { exercise in
                TemplateExercise(
                    exerciseId: exercise.exerciseId,
                    name: exercise.displayName,
                    muscleGroup: exercise.muscleGroup,
                    targetSets: max(1, exercise.workSets.count),
                    target: exercise.target ?? ExerciseTarget(),
                    backup: exercise.backup
                )
            }
        )
    }
}
