import SwiftUI

/// Active workout time. Frozen while paused; "Editing" for a past workout.
struct ElapsedTimeText: View {
    let session: WorkoutSession
    let clock: WorkoutClock?

    var body: some View {
        if session.isEditingPast == true {
            Text("Editing · \(session.durationMinutes) min")
        } else if let clock, clock.isPaused {
            Text(Duration.seconds(clock.activeTime(since: session.startDate, at: .now)), format: .time(pattern: .hourMinuteSecond))
                .monospacedDigit()
                .foregroundStyle(.secondary)
        } else {
            Text(session.startDate.addingTimeInterval(clock?.pausedSeconds ?? 0), style: .timer)
                .monospacedDigit()
        }
    }
}
