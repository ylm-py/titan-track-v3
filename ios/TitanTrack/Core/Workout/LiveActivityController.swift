import ActivityKit
import Foundation

/// Starts, updates and ends the workout Live Activity.
///
/// An actor so updates run one at a time: two quick updates must not both request
/// a new activity. The activity is looked up each time instead of being stored,
/// because `Activity` is not Sendable and looking it up also reattaches after a
/// relaunch.
actor LiveActivityController {
    static let shared = LiveActivityController()

    func show(workoutName: String, state: WorkoutActivityAttributes.ContentState) async {
        // Going stale when the rest ends makes the system redraw it as "next set",
        // even if the app is suspended by then. A stale activity is still ours to update.
        let content = ActivityContent(state: state, staleDate: state.restEndsAt)
        let live = Activity<WorkoutActivityAttributes>.activities.filter {
            $0.activityState == .active || $0.activityState == .stale
        }
        if let running = live.first {
            for extra in live.dropFirst() {
                await extra.end(nil, dismissalPolicy: .immediate)
            }
            await running.update(content)
            return
        }
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
        _ = try? Activity.request(
            attributes: WorkoutActivityAttributes(workoutName: workoutName),
            content: content
        )
    }

    func end() async {
        for running in Activity<WorkoutActivityAttributes>.activities {
            await running.end(nil, dismissalPolicy: .immediate)
        }
    }
}
