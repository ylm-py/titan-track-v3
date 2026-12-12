import ActivityKit
import Foundation

/// Starts, updates and ends the workout Live Activity.
///
/// The activity is looked up each time instead of being stored: `Activity` is not
/// Sendable, and looking it up also reattaches after the app was relaunched.
nonisolated enum LiveActivityController {
    @concurrent static func show(workoutName: String, state: WorkoutActivityAttributes.ContentState) async {
        // Going stale when the rest ends makes the system redraw it as "next set",
        // even if the app is suspended by then.
        let content = ActivityContent(state: state, staleDate: state.restEndsAt)
        if let running = Activity<WorkoutActivityAttributes>.activities.first(where: { $0.activityState == .active }) {
            await running.update(content)
            return
        }
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
        _ = try? Activity.request(
            attributes: WorkoutActivityAttributes(workoutName: workoutName),
            content: content
        )
    }

    @concurrent static func end() async {
        for running in Activity<WorkoutActivityAttributes>.activities {
            await running.end(nil, dismissalPolicy: .immediate)
        }
    }
}
