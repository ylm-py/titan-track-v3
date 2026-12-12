import SwiftUI

/// Today's routine from the plan, with a start button.
struct PlannedRoutineCard: View {
    let template: WorkoutTemplate
    let onStart: (WorkoutTemplate) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.smallSpacing) {
            Label("Today", systemImage: "calendar")
                .font(.subheadline.bold())
                .foregroundStyle(.tint)
            Text(template.name)
                .font(.title2.bold())
            ForEach(template.exercises) { exercise in
                HStack(alignment: .firstTextBaseline) {
                    Text(exercise.name)
                    Spacer()
                    Text(exercise.reps.map { "\(exercise.targetSets) × \($0)" } ?? "\(exercise.targetSets) sets")
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                }
                .font(.subheadline)
            }
            Button("Start workout", systemImage: "play.fill", action: start)
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .padding(.top, Theme.smallSpacing)
        }
        .card()
    }

    private func start() {
        onStart(template)
    }
}
