import Foundation

/// Matches `BodyweightEntry` in the web app.
nonisolated struct BodyweightEntry: Codable, Equatable, Identifiable, Sendable {
    var id: String
    var date: String
    /// Kilograms.
    var weight: Double
}
