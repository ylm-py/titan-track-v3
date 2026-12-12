import Foundation

/// One exercise in a routine. The web type extends `ExerciseTarget`, so the target
/// fields sit flat on this object in Firestore.
nonisolated struct TemplateExercise: Codable, Equatable, Identifiable, Sendable {
    var exerciseId: String
    var name: String
    var muscleGroup: String?
    var targetSets: Int
    var reps: String?
    var restSeconds: Int?
    var note: String?

    var id: String { exerciseId }

    init(exerciseId: String, name: String, muscleGroup: String?, targetSets: Int, target: ExerciseTarget = ExerciseTarget()) {
        self.exerciseId = exerciseId
        self.name = name
        self.muscleGroup = muscleGroup
        self.targetSets = targetSets
        self.target = target
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        exerciseId = try container.decode(String.self, forKey: .exerciseId)
        name = try container.decode(String.self, forKey: .name)
        muscleGroup = try container.decodeIfPresent(String.self, forKey: .muscleGroup)
        targetSets = try container.decodeInt(forKey: .targetSets)
        reps = try container.decodeIfPresent(String.self, forKey: .reps)
        restSeconds = try container.decodeIntIfPresent(forKey: .restSeconds)
        note = try container.decodeIfPresent(String.self, forKey: .note)
    }

    var target: ExerciseTarget {
        get { ExerciseTarget(reps: reps, restSeconds: restSeconds, note: note) }
        set {
            let clean = newValue.cleaned
            reps = clean.reps
            restSeconds = clean.restSeconds
            note = clean.note
        }
    }
}
