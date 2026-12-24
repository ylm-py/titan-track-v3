import SwiftUI

/// One exercise as a website card: header with actions, target, muscles, last time,
/// the form guide and the set grid.
struct ExerciseCard: View {
    @Environment(StateStore.self) private var store
    @Environment(ExerciseCatalog.self) private var catalog
    let exercise: LoggedExercise
    let position: ExercisePosition
    var focusedField: FocusState<SetField?>.Binding
    let onAction: (ExerciseAction) -> Void

    var body: some View {
        let previous = WorkoutHistory.lastSets(for: exercise.exerciseId, in: store.state.history, excluding: store.state.activeWorkout?.id)
        VStack(spacing: 0) {
            ExerciseCardHeader(exercise: exercise, position: position, onAction: onAction)
            Divider().overlay(Color.line)
            let target = TargetFormatter.summary(sets: exercise.sets.count, target: exercise.target)
            if target.isEmpty == false {
                TargetStrip(text: target)
                Divider().overlay(Color.line)
            }
            let drawing = ExerciseDrawings.assetName(for: exercise.exerciseId)
            let activation = catalog.activation(for: exercise.exerciseId, group: exercise.muscleGroup)
            HStack(spacing: Theme.spacing) {
                if let drawing {
                    ExerciseDrawing(assetName: drawing)
                        .frame(width: 150)
                } else {
                    BodyMapPair(levels: activation.levels, height: 68)
                }
                VStack(alignment: .leading, spacing: 6) {
                    MuscleNames(activation: activation)
                    LastTimeText(sets: previous)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, Theme.spacing)
            .padding(.vertical, 10)
            Divider().overlay(Color.line)
            ExerciseGuideView(exerciseID: exercise.exerciseId, name: exercise.displayName, activation: activation, drawing: drawing)
                .padding(.horizontal, Theme.spacing)
                .padding(.vertical, 10)
            Divider().overlay(Color.line)
            SetGrid(exercise: exercise, previous: previous, focusedField: focusedField, onAction: onAction)
                .padding(Theme.spacing)
        }
        .background(Color.surface)
        .clipShape(.rect(cornerRadius: Theme.cornerRadius))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.cornerRadius).strokeBorder(Color.line, lineWidth: 1)
        }
        .shadow(color: .ink.opacity(0.12), radius: 16, y: 12)
    }
}
