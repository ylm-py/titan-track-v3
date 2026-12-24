import Foundation

/// One bar of the volume chart.
nonisolated struct VolumePoint: Equatable, Identifiable, Sendable {
    let id: WorkoutSession.ID
    let date: Date
    let name: String
    let volume: Double
}
