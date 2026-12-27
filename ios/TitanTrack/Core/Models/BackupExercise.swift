import Foundation

/// The exercise to do when the machine is taken.
nonisolated struct BackupExercise: Codable, Equatable, Sendable {
    var exerciseId: String
    var name: String
    var muscleGroup: String?
}
