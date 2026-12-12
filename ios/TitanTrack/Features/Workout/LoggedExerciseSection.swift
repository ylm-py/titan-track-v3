import SwiftUI

/// One exercise in the logger: name, target, last time, form guide and its sets.
struct LoggedExerciseSection: View {
    @Environment(StateStore.self) private var store
    let exercise: LoggedExercise
    let position: ExercisePosition
    var focusedField: FocusState<SetField?>.Binding
    let onAction: (ExerciseAction) -> Void

    var body: some View {
        Section {
            ExerciseInfoRow(exercise: exercise, history: store.state.history, sessionID: store.state.activeWorkout?.id)
            ForEach(exercise.sets.enumerated(), id: \.element.id) { index, set in
                SetRow(
                    number: index + 1,
                    set: set,
                    focusedField: focusedField,
                    onToggle: { onAction(.toggleSet(set.id)) },
                    onEdit: { reps, weight in onAction(.edit(set.id, reps: reps, weight: weight)) }
                )
                .swipeActions {
                    if exercise.sets.count > 1 {
                        Button("Delete set", systemImage: "trash", role: .destructive) { onAction(.removeSet(set.id)) }
                    }
                }
            }
            Button("Add set", systemImage: "plus.circle") { onAction(.addSet) }
                .font(.subheadline)
        } header: {
            ExerciseSectionHeader(exercise: exercise, position: position, onAction: onAction)
        }
    }
}
