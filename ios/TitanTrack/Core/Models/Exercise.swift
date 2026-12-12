import Foundation

/// A catalog exercise, read from the shared `exercises` collection.
nonisolated struct Exercise: Codable, Equatable, Hashable, Identifiable, Sendable {
    var id: String
    var name: String
    var muscleGroup: String
    var category: String
    var equipment: String
    var target: String
    var steps: [String]
}
