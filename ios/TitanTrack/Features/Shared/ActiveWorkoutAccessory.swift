import SwiftUI

/// The bar above the tab bar that reopens the workout in progress.
struct ActiveWorkoutAccessory: View {
    @Environment(StateStore.self) private var store
    @Environment(WorkoutController.self) private var workout
    @Environment(Navigator.self) private var navigator

    var body: some View {
        Button(action: navigator.openWorkout) {
            HStack {
                Label(store.state.activeWorkout?.name ?? "Workout", systemImage: "figure.strengthtraining.traditional")
                    .lineLimit(1)
                Spacer()
                if let start = store.state.activeWorkout?.startDate, workout.clock?.isPaused == false {
                    Text(start.addingTimeInterval(workout.clock?.pausedSeconds ?? 0), style: .timer)
                        .monospacedDigit()
                        .foregroundStyle(.secondary)
                } else if workout.clock?.isPaused == true {
                    Text("Paused")
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.horizontal)
        }
        .buttonStyle(.plain)
        .accessibilityHint("Opens the workout in progress")
    }
}
