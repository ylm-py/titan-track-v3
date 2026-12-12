import SwiftUI

/// The workout logger: sets, targets, form photos, rest timer, reorder and swap.
struct WorkoutView: View {
    @Environment(StateStore.self) private var store
    @Environment(WorkoutController.self) private var workout
    @Environment(\.dismiss) private var dismiss
    @State private var picker: ExercisePickerMode?
    @State private var isConfirmingFinish = false
    @State private var isConfirmingDiscard = false
    @FocusState private var focusedField: SetField?

    var body: some View {
        NavigationStack {
            if let session = store.state.activeWorkout {
                List {
                    WorkoutHeader(session: session)
                    ForEach(session.exercises) { exercise in
                        LoggedExerciseSection(
                            exercise: exercise,
                            position: position(of: exercise, in: session),
                            focusedField: $focusedField,
                            onAction: { handle($0, for: exercise) }
                        )
                    }
                    Section {
                        Button("Add exercise", systemImage: "plus") { picker = .add }
                    }
                }
                .listSectionSpacing(.compact)
                .scrollDismissesKeyboard(.interactively)
                .navigationTitle(session.name)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar { toolbar(for: session) }
                .safeAreaInset(edge: .bottom) {
                    RestTimerBar()
                }
                .sensoryFeedback(.success, trigger: workout.restFinishedCount)
                .sheet(item: $picker) { mode in
                    ExercisePickerView(title: mode.title, onPick: { pick($0, mode: mode) })
                }
                .confirmationDialog("Finish workout?", isPresented: $isConfirmingFinish, titleVisibility: .visible) {
                    Button("Finish and save", action: finish)
                } message: {
                    Text(finishMessage(for: session))
                }
                .confirmationDialog("Discard this workout?", isPresented: $isConfirmingDiscard, titleVisibility: .visible) {
                    Button("Discard", role: .destructive, action: discard)
                } message: {
                    Text("Nothing from this session will be saved.")
                }
            } else {
                ContentUnavailableView("No workout running", systemImage: "figure.strengthtraining.traditional")
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("Close", action: dismiss.callAsFunction)
                        }
                    }
            }
        }
    }

    @ToolbarContentBuilder
    private func toolbar(for session: WorkoutSession) -> some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button("Minimize", systemImage: "chevron.down", action: dismiss.callAsFunction)
        }
        ToolbarItem(placement: .confirmationAction) {
            Button("Finish") { isConfirmingFinish = true }
        }
        ToolbarItem(placement: .topBarTrailing) {
            Menu("More", systemImage: "ellipsis") {
                if session.isEditingPast != true {
                    Button(workout.clock?.isPaused == true ? "Resume" : "Pause",
                           systemImage: workout.clock?.isPaused == true ? "play" : "pause",
                           action: workout.togglePause)
                }
                Button("Discard workout", systemImage: "trash", role: .destructive) { isConfirmingDiscard = true }
            }
        }
        ToolbarItemGroup(placement: .keyboard) {
            Spacer()
            Button("Done") { focusedField = nil }
        }
    }

    private func position(of exercise: LoggedExercise, in session: WorkoutSession) -> ExercisePosition {
        let index = session.exercises.firstIndex { $0.id == exercise.id } ?? 0
        return ExercisePosition(isFirst: index == 0, isLast: index == session.exercises.count - 1)
    }

    private func handle(_ action: ExerciseAction, for exercise: LoggedExercise) {
        switch action {
        case .moveUp: workout.update { $0.moveExercise(id: exercise.id, by: -1) }
        case .moveDown: workout.update { $0.moveExercise(id: exercise.id, by: 1) }
        case .swap: picker = .replace(exercise.id)
        case .remove: workout.update { $0.removeExercise(id: exercise.id) }
        case .addSet: workout.update { $0.addSet(toExercise: exercise.id) }
        case .removeSet(let setID): workout.update { $0.removeSet(id: setID, fromExercise: exercise.id) }
        case .toggleSet(let setID): workout.toggleSet(setID, in: exercise)
        case .edit(let setID, let reps, let weight):
            workout.update { session in
                guard let e = session.exercises.firstIndex(where: { $0.id == exercise.id }),
                      let s = session.exercises[e].sets.firstIndex(where: { $0.id == setID }) else { return }
                session.exercises[e].sets[s].reps = reps
                session.exercises[e].sets[s].weight = weight
            }
        }
    }

    private func pick(_ exercise: Exercise, mode: ExercisePickerMode) {
        switch mode {
        case .add: workout.update { $0.addExercise(exercise) }
        case .replace(let id): workout.update { $0.replaceExercise(id: id, with: exercise) }
        }
    }

    private func finishMessage(for session: WorkoutSession) -> String {
        let open = session.totalSetCount - session.finishedSetCount
        return open > 0 ? "\(open) \(open == 1 ? "set is" : "sets are") not ticked and will not count." : "Great session."
    }

    private func finish() {
        Task {
            await workout.finish()
            dismiss()
        }
    }

    private func discard() {
        Task {
            await workout.discard()
            dismiss()
        }
    }
}
