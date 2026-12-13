import Foundation

nonisolated extension WorkoutSet {
    /// Unticked sets for a new workout; always at least one. With last time's sets,
    /// set n starts with last time's set n, and extra sets repeat the last one.
    static func fresh(count: Int, copying previous: [WorkoutSet] = []) -> [WorkoutSet] {
        (0..<max(1, count)).map { index in
            guard let source = previous.indices.contains(index) ? previous[index] : previous.last else {
                return WorkoutSet()
            }
            return WorkoutSet(reps: source.reps, weight: source.weight)
        }
    }

    /// True when this set is better than `other`: more weight, or the same weight for more reps.
    func beats(_ other: WorkoutSet) -> Bool {
        weight > other.weight || (weight == other.weight && reps > other.reps)
    }
}
