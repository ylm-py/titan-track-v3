import ActivityKit
import SwiftUI
import WidgetKit

/// The workout on the Lock Screen and in the Dynamic Island, with skip-rest and
/// pause buttons that work without opening the app.
struct WorkoutLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: WorkoutActivityAttributes.self) { context in
            WorkoutLockScreenView(context: context)
                .activityBackgroundTint(.black.opacity(0.6))
                .activitySystemActionForegroundColor(.white)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Label(context.attributes.workoutName, systemImage: "dumbbell.fill")
                        .font(.caption)
                        .lineLimit(1)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text("\(context.state.finishedSets)/\(context.state.totalSets) sets")
                        .font(.caption)
                        .monospacedDigit()
                }
                DynamicIslandExpandedRegion(.center) {
                    VStack(spacing: 2) {
                        Text(context.state.exerciseName)
                            .font(.headline)
                            .lineLimit(1)
                        Text(context.state.detail)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                DynamicIslandExpandedRegion(.bottom) {
                    WorkoutActivityControls(state: context.state)
                }
            } compactLeading: {
                Image(systemName: context.state.isResting ? "timer" : "dumbbell.fill")
                    .foregroundStyle(Color.brand)
            } compactTrailing: {
                CompactTimerText(state: context.state)
            } minimal: {
                Image(systemName: context.state.isResting ? "timer" : "dumbbell.fill")
                    .foregroundStyle(Color.brand)
            }
            .keylineTint(Color.brand)
            .widgetURL(URL(string: "titantrack://workout"))
        }
    }
}
