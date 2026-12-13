import SwiftUI

/// The SET / KG / REPS / ✓ grid with its rows and the dashed "Add set" button.
struct SetGrid: View {
    let exercise: LoggedExercise
    /// Last time's working sets, shown next to each set.
    let previous: [WorkoutSet]
    var focusedField: FocusState<SetField?>.Binding
    let onAction: (ExerciseAction) -> Void

    var body: some View {
        VStack(spacing: Theme.smallSpacing) {
            HStack(spacing: 12) {
                Text("SET").frame(width: SetRow.numberWidth)
                Text("LAST").frame(width: SetRow.previousWidth)
                Text("KG").frame(maxWidth: .infinity)
                Text("REPS").frame(maxWidth: .infinity)
                Image(systemName: "checkmark").frame(width: SetRow.buttonSize)
                    .accessibilityHidden(true)
            }
            .font(AppFont.body(12, .medium, relativeTo: .caption))
            .tracking(0.8)
            .foregroundStyle(Color.muted)
            .padding(.horizontal, Theme.smallSpacing)

            ForEach(exercise.sets.enumerated(), id: \.element.id) { index, set in
                SetRow(
                    number: index + 1,
                    set: set,
                    previous: previous.indices.contains(index) ? previous[index] : nil,
                    canDelete: exercise.sets.count > 1,
                    focusedField: focusedField,
                    onToggle: { onAction(.toggleSet(set.id)) },
                    onDelete: { onAction(.removeSet(set.id)) },
                    onEdit: { reps, weight in onAction(.edit(set.id, reps: reps, weight: weight)) }
                )
            }

            Button { onAction(.addSet) } label: {
                Label("Add set", systemImage: "plus")
            }
            .buttonStyle(OutlineButtonStyle(dashed: true))
            .padding(.top, Theme.smallSpacing)

            if exercise.sets.contains(where: \.isMissed) {
                Text("Red sets were missed and don't count. Tap one again to undo.")
                    .font(AppFont.body(12, relativeTo: .caption))
                    .foregroundStyle(Color.faint)
                    .multilineTextAlignment(.center)
            }
        }
    }
}
