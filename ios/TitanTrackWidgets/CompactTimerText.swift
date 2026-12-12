import SwiftUI

/// Rest left while resting, otherwise the workout time.
struct CompactTimerText: View {
    let state: WorkoutActivityAttributes.ContentState

    var body: some View {
        if state.isPaused {
            Image(systemName: "pause.fill")
        } else if let ends = state.restEndsAt, ends > .now {
            Text(timerInterval: Date.now...ends, countsDown: true)
                .monospacedDigit()
                .frame(maxWidth: 44)
                .foregroundStyle(Color.brand)
        } else {
            Text(state.effectiveStart, style: .timer)
                .monospacedDigit()
                .frame(maxWidth: 52)
        }
    }
}
