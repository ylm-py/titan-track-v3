import Foundation

/// Adds up sets per muscle over many exercises. A set counts fully for the main muscle
/// and half for each helper.
nonisolated struct MuscleLoad: Equatable, Sendable {
    private(set) var sets: [Muscle: Double] = [:]

    mutating func add(_ count: Int, of activation: MuscleActivation) {
        guard count > 0 else { return }
        for muscle in activation.main { sets[muscle, default: 0] += Double(count) }
        for muscle in activation.helpers { sets[muscle, default: 0] += Double(count) / 2 }
    }

    /// Most trained first; ties keep the order of `Muscle`.
    var ranked: [MuscleSets] {
        Muscle.allCases
            .compactMap { muscle in sets[muscle].map { MuscleSets(muscle: muscle, sets: $0) } }
            .enumerated()
            .sorted { ($1.element.sets, $0.offset) < ($0.element.sets, $1.offset) }
            .map(\.element)
    }

    /// Shades for one routine: compared with its own most trained muscle.
    var relativeLevels: [Muscle: Double] {
        guard let most = sets.values.max(), most > 0 else { return [:] }
        return sets.mapValues { MuscleShade(share: $0 / most).level }
    }

    /// Shades for a week: fixed steps, so two weeks can be compared.
    var weeklyLevels: [Muscle: Double] {
        sets.mapValues { MuscleShade(weeklySets: $0).level }
    }
}
