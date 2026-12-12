import SwiftUI

/// "barbell bench press · 4 × 5–7 · rest 3 min".
struct RoutineExerciseLine: View {
    let exercise: TemplateExercise

    var body: some View {
        let target = TargetFormatter.summary(sets: exercise.targetSets, target: exercise.target)
        Text("\(Text(exercise.name).foregroundStyle(Color.muted))\(Text(target.isEmpty ? "" : " · \(target)").foregroundStyle(Color.faint))")
            .font(AppFont.body(13, relativeTo: .caption))
            .lineLimit(1)
    }
}
