import Foundation

/// How many sets one muscle got.
nonisolated struct MuscleSets: Equatable, Identifiable, Sendable {
    let muscle: Muscle
    let sets: Double

    var id: Muscle { muscle }
}
