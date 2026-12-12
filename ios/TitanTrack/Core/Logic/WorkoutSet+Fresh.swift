import Foundation

nonisolated extension WorkoutSet {
    /// Empty sets for a new workout; always at least one.
    static func fresh(count: Int) -> [WorkoutSet] {
        (0..<max(1, count)).map { _ in WorkoutSet() }
    }
}
