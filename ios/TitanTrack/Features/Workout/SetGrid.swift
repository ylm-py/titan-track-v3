import SwiftUI

/// The SET / KG / REPS / ✓ grid with its rows and the dashed "Add" buttons.
struct SetGrid: View {
    let exercise: LoggedExercise
    /// Last time's working sets are shown next to each set, and records are marked.
    let history: ExerciseHistory
    var focusedField: FocusState<SetField?>.Binding
    let onAction: (ExerciseAction) -> Void

    var body: some View {
        let previous = history.last?.sets ?? []
        let workIDs = exercise.workSets.map(\.id)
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

            ForEach(exercise.sets) { set in
                // Warm-ups have no number, so set 1 is always the first real one.
                let index = workIDs.firstIndex(of: set.id)
                SetRow(
                    number: index.map { $0 + 1 },
                    set: set,
                    previous: index.flatMap { previous.indices.contains($0) ? previous[$0] : nil },
                    isRecord: history.isRecord(set),
                    canDelete: exercise.sets.count > 1,
                    focusedField: focusedField,
                    onToggle: { onAction(.toggleSet(set.id)) },
                    onToggleWarmup: { onAction(.toggleWarmup(set.id)) },
                    onCopy: { onAction(.copySet(set.id)) },
                    onDelete: { onAction(.removeSet(set.id)) },
                    onEdit: { reps, weight in onAction(.edit(set.id, reps: reps, weight: weight)) }
                )
            }

            HStack(spacing: Theme.smallSpacing) {
                Button("Add warm-up", systemImage: "flame") { onAction(.addWarmup) }
                Button("Add set", systemImage: "plus") { onAction(.addSet) }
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
