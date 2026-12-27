import SwiftUI

/// One exercise on a routine card: what it looks like, its name, what it trains and how much.
struct RoutineExerciseRow: View {
    @Environment(ExerciseCatalog.self) private var catalog
    @Environment(\.dynamicTypeSize) private var typeSize
    let exercise: TemplateExercise

    var body: some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.smallSpacing))
            : AnyLayout(HStackLayout(spacing: 14))
        HStack(spacing: Theme.smallSpacing) {
            layout {
                ExerciseThumbnail(exerciseID: exercise.exerciseId, muscleGroup: exercise.muscleGroup, size: CGSize(width: 92, height: 60))
                VStack(alignment: .leading, spacing: 2) {
                    Text(exercise.name.plainExerciseName)
                        .font(AppFont.body(16, .semibold, relativeTo: .headline))
                        .foregroundStyle(Color.ink)
                    Text(catalog.muscleAndEquipment(of: exercise))
                        .font(AppFont.body(14, relativeTo: .subheadline))
                        .foregroundStyle(Color.muted)
                    Text(TargetFormatter.amount(sets: exercise.targetSets, reps: exercise.target.cleaned.reps))
                        .font(AppFont.body(14, .semibold, relativeTo: .subheadline))
                        .foregroundStyle(Color.brand)
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Color.faint)
                .accessibilityHidden(true)
        }
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
        .accessibilityHint("Shows how to do it and your records")
    }
}
