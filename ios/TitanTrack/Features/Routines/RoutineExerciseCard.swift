import SwiftUI

/// One exercise on the routine's own page, with everything to know before starting it.
struct RoutineExerciseCard: View {
    @Environment(ExerciseCatalog.self) private var catalog
    @Environment(\.dynamicTypeSize) private var typeSize
    @AppStorage(WorkoutController.defaultRestKey) private var defaultRest = 90
    let number: Int
    let exercise: TemplateExercise

    var body: some View {
        let target = exercise.target.cleaned
        VStack(alignment: .leading, spacing: 14) {
            NavigationLink(value: ExerciseRoute(exercise)) {
                heading
            }
            .buttonStyle(.plain)
            .accessibilityHint("Shows how to do it and your records")
            factsLayout {
                RoutineFact(title: "Sets", value: "\(exercise.targetSets)")
                if let reps = target.reps { RoutineFact(title: "Reps", value: reps) }
                RoutineFact(title: "Rest", value: TargetFormatter.rest(target.restSeconds ?? defaultRest))
            }
            if let note = target.note {
                Label(note, systemImage: "text.bubble")
                    .foregroundStyle(Color.ink)
                    .accessibilityLabel("Note: \(note)")
            }
            if let backup = exercise.backup {
                Label("If it's taken: \(backup.name.plainExerciseName)", systemImage: "arrow.triangle.2.circlepath")
                    .foregroundStyle(Color.muted)
            }
        }
        .font(AppFont.body(15, relativeTo: .subheadline))
        .card(padding: Theme.spacing)
    }

    private var heading: some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.smallSpacing))
            : AnyLayout(HStackLayout(spacing: 14))
        return HStack(spacing: Theme.smallSpacing) {
            layout {
                ExerciseThumbnail(exerciseID: exercise.exerciseId, muscleGroup: exercise.muscleGroup, size: CGSize(width: 124, height: 80))
                VStack(alignment: .leading, spacing: 4) {
                    Text("\(number). \(exercise.name.plainExerciseName)")
                        .font(AppFont.body(18, .bold, relativeTo: .headline))
                        .foregroundStyle(Color.ink)
                    Text(catalog.muscleAndEquipment(of: exercise))
                        .font(AppFont.body(15, relativeTo: .subheadline))
                        .foregroundStyle(Color.muted)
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
    }

    private var factsLayout: AnyLayout {
        typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: Theme.smallSpacing))
            : AnyLayout(HStackLayout(spacing: Theme.smallSpacing))
    }
}
