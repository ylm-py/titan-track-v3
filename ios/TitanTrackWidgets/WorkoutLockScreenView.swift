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
                    .foregroundStyle(Color.brand)
                Spacer()
                WorkoutElapsedText(state: context.state)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(context.state.exerciseName.uppercased())
                    .font(AppFont.display(21, .bold, relativeTo: .title3))
                    .lineLimit(1)
                Text(context.state.detail)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            ProgressView(value: Double(context.state.finishedSets), total: Double(max(1, context.state.totalSets)))
                .tint(Color.brand)
            WorkoutActivityControls(state: context.state)
        }
        .padding(14)
    }
}
