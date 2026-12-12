import ActivityKit
import SwiftUI
import WidgetKit

struct WorkoutLockScreenView: View {
    let context: ActivityViewContext<WorkoutActivityAttributes>

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label(context.attributes.workoutName, systemImage: "dumbbell.fill")
                    .font(.subheadline.bold())
                    .foregroundStyle(.orange)
                Spacer()
                WorkoutElapsedText(state: context.state)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(context.state.exerciseName)
                    .font(.title3.bold())
                    .lineLimit(1)
                Text(context.state.detail)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            ProgressView(value: Double(context.state.finishedSets), total: Double(max(1, context.state.totalSets)))
                .tint(.orange)
            WorkoutActivityControls(state: context.state)
        }
        .padding(14)
    }
}
