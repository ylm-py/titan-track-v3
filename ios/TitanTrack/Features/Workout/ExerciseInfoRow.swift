import SwiftUI

/// Target, last time's sets and the collapsible form guide.
struct ExerciseInfoRow: View {
    let exercise: LoggedExercise
    let history: [WorkoutSession]
    let sessionID: String?

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.smallSpacing) {
            let target = TargetFormatter.summary(sets: exercise.sets.count, target: exercise.target)
            if target.isEmpty == false {
                Label(target, systemImage: "target")
                    .font(.subheadline)
                    .foregroundStyle(.tint)
            }
            let last = WorkoutHistory.lastSets(for: exercise.exerciseId, in: history, excluding: sessionID)
            if last.isEmpty == false {
                Label("Last: \(last.map { "\($0.weight.formatted()) × \($0.reps)" }.joined(separator: ", "))", systemImage: "clock.arrow.circlepath")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            ExerciseGuideView(exerciseID: exercise.exerciseId, name: exercise.displayName)
        }
    }
}
