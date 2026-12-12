import ActivityKit
import Foundation

/// The Live Activity shown on the Lock Screen and in the Dynamic Island during a workout.
nonisolated struct WorkoutActivityAttributes: ActivityAttributes {
    /// Everything that changes during the workout. Kept small: the limit is 4 KB.
    struct ContentState: Codable, Hashable, Sendable {
        var exerciseName: String
        /// For example "Set 2 of 4 · 5–7 reps".
        var detail: String
        var finishedSets: Int
        var totalSets: Int
        /// Start time shifted forward by paused time, so a running timer shows active time.
        var effectiveStart: Date
        /// Elapsed active time, shown while paused (the clock is frozen).
        var pausedElapsed: TimeInterval?
        var restEndsAt: Date?
        /// Rest left, shown while paused.
        var pausedRestRemaining: TimeInterval?
        var restTotalSeconds: Int

        var isPaused: Bool { pausedElapsed != nil }

        var isResting: Bool {
            if let pausedRestRemaining { return pausedRestRemaining > 0 }
            guard let restEndsAt else { return false }
            return restEndsAt > .now
        }
    }

    var workoutName: String
}
