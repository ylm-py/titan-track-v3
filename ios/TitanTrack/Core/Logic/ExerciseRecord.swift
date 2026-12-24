import Foundation

/// A best set and the day it was done.
nonisolated struct ExerciseRecord: Equatable, Sendable {
    let set: WorkoutSet
    let date: Date
}
