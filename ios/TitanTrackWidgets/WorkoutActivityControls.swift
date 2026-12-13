import AppIntents
import SwiftUI

/// Rest countdown with skip and +15 s, and pause or resume.
struct WorkoutActivityControls: View {
    let state: WorkoutActivityAttributes.ContentState

    var body: some View {
        HStack(spacing: 12) {
            RestStatusText(state: state)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .frame(maxWidth: .infinity, alignment: .leading)
            if state.isResting {
                Button(intent: AddRestTimeIntent()) {
                    Label("Add 15 seconds", systemImage: "goforward.15")
                        .labelStyle(.iconOnly)
                }
                .tint(.gray)
                Button(intent: SkipRestIntent()) {
                    Label("Skip", systemImage: "forward.end.fill")
                        .lineLimit(1)
                        .fixedSize()
                }
                .accessibilityLabel("Skip rest")
                .tint(Color.brand)
            }
            Button(intent: TogglePauseIntent()) {
                Label(state.isPaused ? "Resume" : "Pause", systemImage: state.isPaused ? "play.fill" : "pause.fill")
                    .labelStyle(.iconOnly)
            }
            .tint(state.isPaused ? .green : .gray)
        }
        .buttonStyle(.borderedProminent)
        .font(.subheadline.bold())
    }
}
