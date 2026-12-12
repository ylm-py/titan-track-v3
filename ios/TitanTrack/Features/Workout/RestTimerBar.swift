import SwiftUI

/// The website's rest timer card: progress bar on top, the countdown, −15 s, +15 s
/// and Skip.
struct RestTimerBar: View {
    @Environment(WorkoutController.self) private var workout

    var body: some View {
        if let clock = workout.clock, clock.restTotalSeconds > 0, clock.restRemaining(at: .now) > 0 {
            TimelineView(.periodic(from: .now, by: 0.25)) { context in
                RestTimerCard(clock: clock, now: context.date)
            }
            .padding(.horizontal, Theme.spacing)
            .padding(.bottom, Theme.smallSpacing)
        } else if workout.clock?.isPaused == true {
            Button(action: workout.togglePause) {
                Label("Resume workout", systemImage: "play.fill")
            }
            .buttonStyle(.brandFullWidth)
            .padding(.horizontal, Theme.spacing)
            .padding(.bottom, Theme.smallSpacing)
        }
    }
}
