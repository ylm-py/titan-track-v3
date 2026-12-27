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
        let session = store.state.activeWorkout
        let history = ExerciseHistory(
            exerciseID: exercise.exerciseId,
            sessions: store.state.history,
            excluding: session?.id,
            before: session?.isEditingPast == true ? session?.startDate : nil
        )
        let previous = history.last?.sets ?? []
        let equipment = catalog.exercise(withID: exercise.exerciseId)?.equipment ?? ""
        VStack(spacing: 0) {
            ExerciseCardHeader(exercise: exercise, position: position, onAction: onAction)
            Divider().overlay(Color.line)
            let target = TargetFormatter.summary(sets: exercise.workSets.count, target: exercise.target)
            if target.isEmpty == false {
                TargetStrip(text: target)
                Divider().overlay(Color.line)
            }
            if let backup = usableBackup {
                BackupStrip(backup: backup, isSwapped: exercise.isBackup == true) { onAction(.swapWithBackup) }
                Divider().overlay(Color.line)
            }
            if let suggestion = suggestion(from: history, equipment: equipment) {
                SuggestionStrip(
                    suggestion: suggestion,
                    isMachine: WeightConvention(equipment: equipment, name: exercise.displayName) == .plain && equipment != "body weight",
                    onUse: { onAction(.apply(suggestion)) }
                )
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
                    BestText(history: history, sets: exercise.sets)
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
            VStack(spacing: Theme.smallSpacing) {
                WeightNote(
                    exerciseID: exercise.exerciseId,
                    convention: WeightConvention(equipment: equipment, name: exercise.displayName),
                    weight: (exercise.nextSet ?? exercise.workSets.last)?.weight ?? 0
                )
                SetGrid(exercise: exercise, history: history, focusedField: focusedField, onAction: onAction)
            }
            .padding(Theme.spacing)
        }
        .background(Color.surface)
        .clipShape(.rect(cornerRadius: Theme.cornerRadius))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.cornerRadius).strokeBorder(Color.line, lineWidth: 1)
        }
        .shadow(color: .ink.opacity(0.12), radius: 16, y: 12)
    }

    /// Gone once a set is ticked, because swapping starts the sets again.
    private var usableBackup: BackupExercise? {
        guard let backup = exercise.backup, exercise.sets.allSatisfy(\.isOpen),
              store.state.activeWorkout?.exercises.contains(where: { $0.exerciseId == backup.exerciseId }) == false else { return nil }
        return backup
    }

    /// Only for a live workout outside a deload week, and only while a set could still use it.
    private func suggestion(from history: ExerciseHistory, equipment: String) -> WeightSuggestion? {
        guard let session = store.state.activeWorkout, session.isEditingPast != true, session.isDeload == false,
              let suggestion = WeightSuggestion(history: history, target: exercise.target, equipment: equipment),
              exercise.workSets.contains(where: { $0.isOpen && suggestion.changes($0) }) else { return nil }
        return suggestion
    }
}
