import Foundation

/// One slice of the muscle group chart.
nonisolated struct MuscleGroupCount: Equatable, Identifiable, Sendable {
    let group: MuscleGroup
    let sets: Int

    var id: MuscleGroup { group }
}
