import SwiftUI

struct RestStatusText: View {
    let state: WorkoutActivityAttributes.ContentState

    var body: some View {
        if let remaining = state.pausedRestRemaining {
            Text("Rest \(Duration.seconds(remaining).formatted(.time(pattern: .minuteSecond)))")
                .monospacedDigit()
        } else if let ends = state.restEndsAt, ends > .now {
            HStack(spacing: 4) {
                Text("Rest")
                Text(timerInterval: Date.now...ends, countsDown: true)
                    .monospacedDigit()
            }
            .foregroundStyle(Color.brand)
        } else {
            Text(state.isPaused ? "Paused" : "Go: next set")
                .foregroundStyle(.secondary)
        }
    }
}
