import Foundation

/// Turns a document from the shared `exercises` collection into an `Exercise`.
/// Mirrors `parseCatalogExercise` on the web.
nonisolated enum CatalogParser {
    private static let muscleGroupsByBodyPart = [
        "chest": "Chest", "back": "Back", "upper legs": "Legs", "lower legs": "Legs",
        "upper arms": "Arms", "lower arms": "Arms", "shoulders": "Shoulders",
        "waist": "Core", "cardio": "Cardio", "neck": "Neck",
    ]

    static func exercise(id: String, data: [String: Any]) -> Exercise? {
        guard let name = data["name"] as? String, name.isEmpty == false,
              let bodyPart = data["body_part"] as? String else { return nil }
        let steps = (data["instruction_steps"] as? [String: Any])?["en"] as? [String] ?? []
        return Exercise(
            id: id,
            name: name,
            muscleGroup: muscleGroupsByBodyPart[bodyPart] ?? "Full Body",
            category: bodyPart,
            equipment: data["equipment"] as? String ?? "",
            target: data["target"] as? String ?? "",
            secondaryMuscles: data["secondary_muscles"] as? [String] ?? [],
            steps: steps
        )
    }
}
