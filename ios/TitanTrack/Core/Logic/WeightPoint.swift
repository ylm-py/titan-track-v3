import Foundation

/// One dot of the bodyweight chart.
nonisolated struct WeightPoint: Equatable, Identifiable, Sendable {
    let id: BodyweightEntry.ID
    let date: Date
    let weight: Double
}
