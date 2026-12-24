import Foundation

/// A catalog exercise, read from the shared `exercises` collection.
nonisolated struct Exercise: Codable, Equatable, Hashable, Identifiable, Sendable {
    var id: String
    var name: String
    var muscleGroup: String
    var category: String
    var equipment: String
    /// The main muscle, in the catalog's words: "lats", "pectorals".
    var target: String
    /// The helper muscles.
    var secondaryMuscles: [String]
    var steps: [String]

    var activation: MuscleActivation {
        MuscleActivation(target: target, secondary: secondaryMuscles)
    }
}
