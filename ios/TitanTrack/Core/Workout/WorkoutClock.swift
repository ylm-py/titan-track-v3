import Foundation

/// Rest timer and pause state of the workout in progress. Kept on this device only:
/// the web app has no pause, and a rest timer belongs to the phone in the gym.
nonisolated struct WorkoutClock: Codable, Equatable, Sendable {
    var workoutID: String
    var pausedAt: Date?
    /// Total paused time before the current pause.
    var pausedSeconds: TimeInterval = 0
    var restEndsAt: Date?
    var restTotalSeconds: Int = 0
    /// Rest left when the workout was paused mid-rest.
    var pausedRestRemaining: TimeInterval?

    var isPaused: Bool { pausedAt != nil }

    func totalPaused(at now: Date) -> TimeInterval {
        pausedSeconds + (pausedAt.map { now.timeIntervalSince($0) } ?? 0)
    }

    func activeTime(since start: Date, at now: Date) -> TimeInterval {
        max(0, now.timeIntervalSince(start) - totalPaused(at: now))
    }

    func restRemaining(at now: Date) -> TimeInterval {
        if let pausedRestRemaining { return pausedRestRemaining }
        guard let restEndsAt else { return 0 }
        return max(0, restEndsAt.timeIntervalSince(now))
    }

    mutating func startRest(seconds: Int, at now: Date) {
        restTotalSeconds = seconds
        if isPaused {
            pausedRestRemaining = TimeInterval(seconds)
            restEndsAt = nil
        } else {
            restEndsAt = now.addingTimeInterval(TimeInterval(seconds))
            pausedRestRemaining = nil
        }
    }

    mutating func addRest(seconds: Int, at now: Date) {
        if let remaining = pausedRestRemaining {
            pausedRestRemaining = remaining + TimeInterval(seconds)
        } else if let restEndsAt, restEndsAt > now {
            self.restEndsAt = restEndsAt.addingTimeInterval(TimeInterval(seconds))
        } else {
            startRest(seconds: seconds, at: now)
            return
        }
        restTotalSeconds += seconds
    }

    /// Adds or removes rest time. Removing more than is left ends the rest.
    mutating func adjustRest(by seconds: Int, at now: Date) {
        guard seconds < 0 else {
            addRest(seconds: seconds, at: now)
            return
        }
        if let remaining = pausedRestRemaining {
            let left = remaining + TimeInterval(seconds)
            if left <= 0 { clearRest() } else { pausedRestRemaining = left }
        } else if let restEndsAt {
            let ends = restEndsAt.addingTimeInterval(TimeInterval(seconds))
            if ends <= now { clearRest() } else { self.restEndsAt = ends }
        } else {
            return
        }
        if restTotalSeconds > 0 {
            restTotalSeconds = max(1, restTotalSeconds + seconds)
        }
    }

    mutating func clearRest() {
        restEndsAt = nil
        pausedRestRemaining = nil
        restTotalSeconds = 0
    }

    /// Pauses the workout clock and freezes the rest timer, or resumes both.
    mutating func togglePause(at now: Date) {
        if let pausedAt {
            pausedSeconds += now.timeIntervalSince(pausedAt)
            self.pausedAt = nil
            if let remaining = pausedRestRemaining {
                restEndsAt = remaining > 0 ? now.addingTimeInterval(remaining) : nil
                pausedRestRemaining = nil
            }
        } else {
            pausedAt = now
            if let restEndsAt {
                let remaining = restEndsAt.timeIntervalSince(now)
                pausedRestRemaining = remaining > 0 ? remaining : nil
                self.restEndsAt = nil
            }
        }
    }
}
