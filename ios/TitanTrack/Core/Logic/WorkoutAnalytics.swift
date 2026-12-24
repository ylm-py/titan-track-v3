import Foundation

/// The numbers behind the Analytics screen. Same rules as the website: only sets
/// ticked with at least one rep count.
nonisolated enum WorkoutAnalytics {
    /// The most recent workouts, oldest first, for the volume chart.
    static func volumePoints(in history: [WorkoutSession], limit: Int = 10) -> [VolumePoint] {
        history
            .sorted { $0.startDate < $1.startDate }
            .suffix(limit)
            .map { VolumePoint(id: $0.id, date: $0.startDate, name: $0.name, volume: $0.volume) }
    }

    static func totalVolume(in history: [WorkoutSession]) -> Double {
        history.reduce(0) { $0 + $1.volume }
    }

    /// Working sets per muscle group, in the fixed `MuscleGroup` order so a group keeps
    /// its place and color as the numbers change. Groups without sets are left out.
    /// - Parameter catalogGroup: looks up the group for old logs that did not store one.
    static func muscleGroupCounts(
        in history: [WorkoutSession],
        catalogGroup: (_ exerciseID: String) -> String?
    ) -> [MuscleGroupCount] {
        var sets: [MuscleGroup: Int] = [:]
        for exercise in history.flatMap(\.exercises) {
            let name = exercise.muscleGroup ?? catalogGroup(exercise.exerciseId)
            sets[MuscleGroup(name: name), default: 0] += exercise.sets.count(where: \.isWorking)
        }
        return MuscleGroup.allCases.compactMap { group in
            guard let count = sets[group], count > 0 else { return nil }
            return MuscleGroupCount(group: group, sets: count)
        }
    }

    /// Logged bodyweights, oldest first. Entries with an unreadable date are skipped.
    static func weightPoints(in log: [BodyweightEntry]) -> [WeightPoint] {
        log
            .compactMap { entry in
                ISODate.date(from: entry.date).map { WeightPoint(id: entry.id, date: $0, weight: entry.weight) }
            }
            .sorted { $0.date < $1.date }
    }
}
