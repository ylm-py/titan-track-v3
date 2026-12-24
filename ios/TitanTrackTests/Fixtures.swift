import Foundation
@testable import TitanTrack

enum Fixtures {
    static let bench = TemplateExercise(
        exerciseId: "0025",
        name: "barbell bench press",
        muscleGroup: "Chest",
        targetSets: 4,
        target: ExerciseTarget(reps: " 5–7 ", restSeconds: 180, note: "start 40–50 kg")
    )

    static let curl = TemplateExercise(exerciseId: "0031", name: "barbell curl", muscleGroup: "Arms", targetSets: 0)

    static let upperA = WorkoutTemplate(id: "tpl_a", name: "Bulk · Upper A", exercises: [bench, curl])

    static func exercise(_ id: String, _ name: String) -> Exercise {
        Exercise(id: id, name: name, muscleGroup: "Back", category: "back", equipment: "dumbbell", target: "lats", secondaryMuscles: ["biceps"], steps: [])
    }

    static func session(on date: Date, sets: [WorkoutSet], exerciseID: String = "0025") -> WorkoutSession {
        WorkoutSession(
            date: ISODate.string(from: date),
            name: "Upper A",
            exercises: [LoggedExercise(exerciseId: exerciseID, name: "bench", muscleGroup: "Chest", sets: sets)]
        )
    }
}
