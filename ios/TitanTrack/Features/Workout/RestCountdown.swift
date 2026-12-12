import SwiftUI

/// "Rest 1:24" counting down, or frozen while paused.
struct RestCountdown: View {
    let clock: WorkoutClock

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(clock.isPaused ? "Paused" : "Rest")
                .font(.footnote)
                .foregroundStyle(.secondary)
            if let ends = clock.restEndsAt, clock.isPaused == false {
                Text(timerInterval: Date.now...ends, countsDown: true)
                    .font(.title2.bold())
                    .monospacedDigit()
            } else {
                Text(Duration.seconds(clock.restRemaining(at: .now)), format: .time(pattern: .minuteSecond))
                    .font(.title2.bold())
                    .monospacedDigit()
            }
        }
    }
}
