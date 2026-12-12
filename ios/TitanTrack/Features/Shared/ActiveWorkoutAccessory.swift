import SwiftUI

/// The "IN PROGRESS · Resume" bar above the tab bar, like the website's banner.
struct ActiveWorkoutAccessory: View {
    @Environment(StateStore.self) private var store
    @Environment(WorkoutController.self) private var workout
    @Environment(Navigator.self) private var navigator

    var body: some View {
        let active = store.state.activeWorkout
        Button(action: navigator.openWorkout) {
            HStack(spacing: 12) {
                Image(systemName: "play.fill")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(Color.onBrand)
                    .frame(width: 30, height: 30)
                    .background(Color.brand, in: .rect(cornerRadius: Theme.smallCornerRadius))
                VStack(alignment: .leading, spacing: 0) {
                    Text(active?.isEditingPast == true ? "EDITING WORKOUT" : workout.clock?.isPaused == true ? "PAUSED" : "IN PROGRESS")
                        .font(AppFont.display(14, .bold, relativeTo: .caption))
                        .tracking(0.6)
                        .foregroundStyle(Color.brand)
                    Text(active?.name ?? "Workout")
                        .font(AppFont.body(13, relativeTo: .caption))
                        .foregroundStyle(Color.ink)
                        .lineLimit(1)
                }
                Spacer()
                if let start = active?.startDate, active?.isEditingPast != true, workout.clock?.isPaused == false {
                    Text(start.addingTimeInterval(workout.clock?.pausedSeconds ?? 0), style: .timer)
                        .font(AppFont.mono(14, .medium))
                        .foregroundStyle(Color.muted)
                }
                Text("Resume")
                    .font(AppFont.body(13, .semibold, relativeTo: .caption))
                    .foregroundStyle(Color.brand)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Color.brand.opacity(0.15), in: .capsule)
            }
            .padding(.horizontal, 12)
        }
        .buttonStyle(.plain)
        .accessibilityHint("Opens the workout in progress")
    }
}
