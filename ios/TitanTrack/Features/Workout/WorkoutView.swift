import SwiftUI

/// The workout logger, laid out like the website: one card per exercise with its
/// target, last time, form guide and set grid, and the rest timer card at the bottom.
struct WorkoutView: View {
    @Environment(StateStore.self) private var store
    @Environment(WorkoutController.self) private var workout
    @Environment(\.dismiss) private var dismiss
    @State private var picker: ExercisePickerMode?
    @State private var details: ExerciseRoute?
    @State private var isConfirmingFinish = false
    @State private var isConfirmingDiscard = false
    @State private var savedRoutineName: String?
    @State private var undo: WorkoutUndo?
    @FocusState private var focusedField: SetField?

    var body: some View {
        NavigationStack {
            if let session = store.state.activeWorkout {
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        if session.isEditingPast == true {
                            PastWorkoutCard(session: session)
                        }
                        Text(tip(for: session))
                            .font(AppFont.body(13, relativeTo: .footnote))
                            .foregroundStyle(session.isDeload ? Color.brand : Color.faint)
                        if session.exercises.isEmpty {
                            EmptyCard(systemImage: "dumbbell", title: "No exercises yet", message: "Tap the button below to start.")
                        }
                        ForEach(session.exercises) { exercise in
                            ExerciseCard(
                                exercise: exercise,
                                position: position(of: exercise, in: session),
                                focusedField: $focusedField,
                                onAction: { handle($0, for: exercise) }
                            )
                        }
                        WorkoutFooterButtons(
                            onAddExercise: { picker = .add },
                            onSaveRoutine: { saveAsRoutine(session) },
                            onDiscard: { isConfirmingDiscard = true },
                            canSaveRoutine: session.exercises.isEmpty == false && session.isEditingPast != true
                        )
                    }
                    .padding(Theme.spacing)
                }
                .scrollDismissesKeyboard(.interactively)
                .safeAreaInset(edge: .top, spacing: 0) {
                    WorkoutTopBar(session: session, onMinimize: dismiss.callAsFunction, onFinish: { isConfirmingFinish = true })
                }
                .safeAreaInset(edge: .bottom, spacing: 0) {
                    VStack(spacing: 0) {
                        if let undo {
                            UndoBar(message: undo.message, onUndo: restoreDeleted)
                                .transition(.move(edge: .bottom).combined(with: .opacity))
                        }
                        RestTimerBar()
                    }
                }
                .task(id: undo) {
                    guard undo != nil, (try? await Task.sleep(for: UndoBar.duration)) != nil else { return }
                    withAnimation { undo = nil }
                }
                .keepScreenOn(while: session.isEditingPast != true)
                .toolbarVisibility(.hidden, for: .navigationBar)
                .toolbar {
                    ToolbarItemGroup(placement: .keyboard) {
                        Spacer()
                        Button("Done") { focusedField = nil }
                    }
                }
                .appBackground()
                .sensoryFeedback(.success, trigger: workout.restFinishedCount)
                .sheet(item: $picker) { mode in
                    ExercisePickerView(title: mode.title, replacing: exercise(for: mode, in: session), hiding: hiddenExercises(for: mode, in: session), onPick: { pick($0, mode: mode) })
                }
                .sheet(item: $details) { route in
                    NavigationStack {
                        ExerciseDetailView(route: route)
                            .toolbar {
                                ToolbarItem(placement: .cancellationAction) {
                                    Button("Close") { details = nil }
                                }
                            }
                    }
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
                .alert("Routine saved", isPresented: isShowingSavedAlert) {
                } message: {
                    Text("\(savedRoutineName ?? "") is now in your routines.")
                }
            } else {
                ContentUnavailableView("No workout running", systemImage: "figure.strengthtraining.traditional")
                    .appBackground()
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("Close", action: dismiss.callAsFunction)
                        }
                    }
            }
        }
    }

    private static let tip = "Sets start with last time's numbers: beat them. Couldn't do a set? Set reps to 0 and tick it: it's marked missed. Swipe a set left to delete it, right to copy it. Tap its number for a warm-up."
    private static let deloadTip = "Deload week: same weights, half the sets. Leave every set feeling easy. The next normal workout starts from your last normal one."

    private static let pastTip = "Correct the numbers, tick the sets you did, then tap Finish. New sets start with your numbers from before that day."

    private func tip(for session: WorkoutSession) -> String {
        if session.isEditingPast == true { return Self.pastTip }
        return session.isDeload ? Self.deloadTip : Self.tip
    }

    private var isShowingSavedAlert: Binding<Bool> {
        Binding { savedRoutineName != nil } set: { if $0 == false { savedRoutineName = nil } }
    }

    private func exercise(for mode: ExercisePickerMode, in session: WorkoutSession) -> LoggedExercise? {
        guard case .replace(let id) = mode else { return nil }
        return session.exercises.first { $0.id == id }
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
        case .swapWithBackup:
            workout.update(focusing: exercise.id) { [history = store.state.history] in $0.swapWithBackup(id: exercise.id, history: history) }
        case .remove:
            let index = store.state.activeWorkout?.exercises.firstIndex { $0.id == exercise.id }
            workout.update { $0.removeExercise(id: exercise.id) }
            withAnimation { undo = index.map { .exercise(exercise, index: $0) } }
        case .showDetails: details = ExerciseRoute(exercise)
        case .addWarmup: workout.update(focusing: exercise.id) { $0.addWarmup(toExercise: exercise.id) }
        case .toggleWarmup(let setID): workout.update { $0.toggleWarmup(id: setID, inExercise: exercise.id) }
        case .apply(let suggestion): workout.update(focusing: exercise.id) { $0.apply(suggestion, toExercise: exercise.id) }
        case .addSet: workout.update(focusing: exercise.id) { $0.addSet(toExercise: exercise.id) }
        case .copySet(let setID): workout.update(focusing: exercise.id) { $0.copySet(id: setID, inExercise: exercise.id) }
        case .removeSet(let setID):
            guard exercise.sets.count > 1, let index = exercise.sets.firstIndex(where: { $0.id == setID }) else { return }
            workout.update { $0.removeSet(id: setID, fromExercise: exercise.id) }
            withAnimation { undo = .set(exercise.sets[index], index: index, exerciseID: exercise.id) }
        case .toggleSet(let setID): workout.toggleSet(setID, in: exercise)
        case .edit(let setID, let reps, let weight):
            workout.update(focusing: exercise.id) { session in
                guard let e = session.exercises.firstIndex(where: { $0.id == exercise.id }),
                      let s = session.exercises[e].sets.firstIndex(where: { $0.id == setID }) else { return }
                session.exercises[e].sets[s].reps = reps
                session.exercises[e].sets[s].weight = weight
            }
        }
    }

    private func restoreDeleted() {
        guard let undo else { return }
        workout.update { $0.restore(undo) }
        withAnimation { self.undo = nil }
    }

    /// Swapping to an exercise that is already in the workout does nothing.
    private func hiddenExercises(for mode: ExercisePickerMode, in session: WorkoutSession) -> Set<String> {
        if case .add = mode { return [] }
        return Set(session.exercises.map(\.exerciseId))
    }

    private func pick(_ exercise: Exercise, mode: ExercisePickerMode) {
        switch mode {
        case .add: workout.update { [history = store.state.history] in $0.addExercise(exercise, history: history) }
        case .replace(let id):
            workout.update(focusing: id) { [history = store.state.history] in $0.replaceExercise(id: id, with: exercise, history: history) }
        }
    }

    private func saveAsRoutine(_ session: WorkoutSession) {
        workout.saveAsRoutine(named: session.name)
        savedRoutineName = session.name
    }

    private func finishMessage(for session: WorkoutSession) -> String {
        let open = session.totalSetCount - session.finishedSetCount
        if open > 0 { return "\(open) \(open == 1 ? "set is" : "sets are") not ticked and will not count." }
        guard session.isEditingPast == true else { return "Great session." }
        return "It will be saved on \(session.startDate.formatted(.dateTime.weekday(.wide).day().month(.wide)))."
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
