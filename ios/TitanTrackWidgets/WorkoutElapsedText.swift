import SwiftUI

struct WorkoutElapsedText: View {
    let state: WorkoutActivityAttributes.ContentState

    var body: some View {
        if let elapsed = state.pausedElapsed {
            Text("Paused · \(Duration.seconds(elapsed).formatted(.time(pattern: .hourMinuteSecond)))")
        } else {
            Text(state.effectiveStart, style: .timer)
                .monospacedDigit()
        }
    }
}
