import SwiftUI

/// The rest countdown pinned above the bottom edge, with skip and +15 s.
struct RestTimerBar: View {
    @Environment(WorkoutController.self) private var workout

    var body: some View {
        if let clock = workout.clock, clock.restTotalSeconds > 0, clock.restRemaining(at: .now) > 0 || clock.isPaused {
            HStack(spacing: Theme.spacing) {
                RestCountdown(clock: clock)
                Spacer()
                Button("Add 15 seconds", systemImage: "goforward.15") { workout.addRest() }
                    .labelStyle(.iconOnly)
                Button("Skip rest", systemImage: "forward.end.fill", action: workout.skipRest)
                    .labelStyle(.iconOnly)
                    .buttonStyle(.borderedProminent)
            }
            .font(.title3)
            .padding(.horizontal, Theme.spacing)
            .padding(.vertical, Theme.smallSpacing)
            .glassEffect(in: .capsule)
            .padding(.horizontal)
            .padding(.bottom, Theme.smallSpacing)
        } else if workout.clock?.isPaused == true {
            Button("Resume workout", systemImage: "play.fill", action: workout.togglePause)
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .padding(.bottom, Theme.smallSpacing)
        }
    }
}
