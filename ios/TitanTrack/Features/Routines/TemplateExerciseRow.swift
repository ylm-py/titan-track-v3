import SwiftUI

struct TemplateExerciseRow: View {
    let exercise: TemplateExercise

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(exercise.name)
                .font(.headline)
            let summary = TargetFormatter.summary(sets: exercise.targetSets, target: exercise.target)
            Text(summary.isEmpty ? "^[\(exercise.targetSets) set](inflect: true)" : summary)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }
}
