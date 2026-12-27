import Foundation

/// How fast bodyweight should change, in kilograms per week. Negative is losing.
nonisolated struct WeightPace: Codable, Equatable, Sendable {
    var min: Double
    var max: Double

    static let gain = WeightPace(min: 0.25, max: 0.5)
    static let lose = WeightPace(min: -0.75, max: -0.25)
    static let hold = WeightPace(min: -0.1, max: 0.1)

    /// Holding means the range has zero in it.
    var isHolding: Bool { min < 0 && max > 0 }
}
