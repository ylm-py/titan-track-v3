import Foundation

/// Matches `UserProfile` in the web app. Numbers are doubles because the web stores
/// plain JavaScript numbers.
nonisolated struct UserProfile: Codable, Equatable, Sendable {
    var name: String
    var age: Double
    /// Centimetres.
    var height: Double
    /// Kilograms.
    var weight: Double
    var goalWeight: Double
    /// "HH:mm".
    var preferredWorkoutTime: String?
    var weightPace: WeightPace?
}
