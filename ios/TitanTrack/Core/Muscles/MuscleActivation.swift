import Foundation

/// The muscles one exercise trains: the main ones and the helpers.
nonisolated struct MuscleActivation: Equatable, Sendable {
    let main: Set<Muscle>
    let helpers: Set<Muscle>
    /// "Lats": more exact than the area on the map, which has no lats of its own.
    let mainName: String
    /// "biceps, rhomboids": the catalog's own words. Empty when unknown.
    let helperNames: String

    private static let friendlyNames = [
        "pectorals": "Chest", "delts": "Shoulders", "spine": "Lower back", "abductors": "Outer hips",
        "cardiovascular system": "Cardio", "levator scapulae": "Neck", "serratus anterior": "Side of the ribs",
    ]

    private static let musclesByGroup: [String: Set<Muscle>] = [
        "Chest": [.chest], "Back": [.upperBack], "Legs": [.quads, .hamstrings, .glutes],
        "Arms": [.biceps, .triceps], "Shoulders": [.shoulders], "Core": [.abs], "Neck": [.neck],
    ]

    /// From the catalog's `target` and `secondary_muscles`.
    init(target: String, secondary: [String]) {
        let main = Set([target].compactMap(Muscle.init(catalogName:)))
        self.main = main
        helpers = Set(secondary.compactMap(Muscle.init(catalogName:))).subtracting(main)
        mainName = Self.friendlyNames[target] ?? target.prefix(1).uppercased() + target.dropFirst()
        helperNames = secondary.joined(separator: ", ")
    }

    /// For logs whose exercise is not in the catalog: only the muscle group is known.
    init(group: String?) {
        main = group.flatMap { Self.musclesByGroup[$0] } ?? []
        helpers = []
        mainName = group ?? ""
        helperNames = ""
    }

    /// How strongly each area lights up, 0 to 1.
    var levels: [Muscle: Double] {
        var levels = Dictionary(uniqueKeysWithValues: helpers.map { ($0, 0.45) })
        for muscle in main { levels[muscle] = 1 }
        return levels
    }
}
