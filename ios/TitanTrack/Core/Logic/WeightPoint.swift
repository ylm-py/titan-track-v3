import Foundation

/// One weigh-in: a dot of the bodyweight chart and a row of the list.
nonisolated struct WeightPoint: Equatable, Hashable, Identifiable, Sendable {
    let id: BodyweightEntry.ID
    let date: Date
    let weight: Double
    /// Kilograms since the weigh-in before it. Nil for the first one.
    var change: Double?
}
