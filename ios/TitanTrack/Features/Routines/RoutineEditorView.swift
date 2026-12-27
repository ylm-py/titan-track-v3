import SwiftUI

/// Edits a copy of a routine; nothing changes until Save.
struct RoutineEditorView: View {
    @Environment(StateStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var draft: WorkoutTemplate
    @State private var picker: RoutinePicker?

    init(template: WorkoutTemplate) {
        _draft = State(initialValue: template)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Name") {
                    TextField("Routine name", text: $draft.name)
                        .font(AppFont.display(22, .bold))
                }
                .listRowBackground(Color.surface)
                Section {
                    ForEach($draft.exercises) { $exercise in
                        TemplateExerciseEditor(exercise: $exercise) { picker = .backup(for: exercise) }
                    }
                    .onMove(perform: move)
                    .onDelete(perform: delete)
                    Button("Add exercise", systemImage: "plus") { picker = .add }
                        .font(AppFont.body(16, .semibold))
                        .foregroundStyle(Color.brand)
                } header: {
                    Text("Exercises")
                }
                .listRowBackground(Color.surface)
                .font(AppFont.body(16))
                Section {
                } footer: {
                    Text("Reps can be a range like 6–8 or text like \"10 each leg\". Rest is the timer after each set. A backup swaps in with one tap during the workout.")
                }
            }
            .environment(\.editMode, .constant(.active))
            .appBackground()
            .navigationTitle(draft.name.isEmpty ? "New routine" : "Edit routine")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", role: .cancel) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save)
                        .disabled(draft.name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .sheet(item: $picker) { picker in
                switch picker {
                case .add:
                    ExercisePickerView(title: "Add exercise", onPick: add)
                case .backup(let exercise):
                    ExercisePickerView(
                        title: "Backup exercise",
                        replacing: LoggedExercise(exerciseId: exercise.exerciseId, name: exercise.name, muscleGroup: exercise.muscleGroup, sets: []),
                        hiding: Set(draft.exercises.map(\.exerciseId)),
                        onPick: { setBackup($0, for: exercise.id) }
                    )
                }
            }
        }
    }

    private func move(from source: IndexSet, to destination: Int) {
        draft.exercises.move(fromOffsets: source, toOffset: destination)
    }

    private func delete(at offsets: IndexSet) {
        draft.exercises.remove(atOffsets: offsets)
    }

    private func add(_ exercise: Exercise) {
        guard draft.exercises.contains(where: { $0.exerciseId == exercise.id }) == false else { return }
        draft.exercises.append(TemplateExercise(exerciseId: exercise.id, name: exercise.name, muscleGroup: exercise.muscleGroup, targetSets: 3))
    }

    private func setBackup(_ backup: Exercise, for id: TemplateExercise.ID) {
        guard let index = draft.exercises.firstIndex(where: { $0.id == id }) else { return }
        draft.exercises[index].backup = BackupExercise(exerciseId: backup.id, name: backup.name, muscleGroup: backup.muscleGroup)
    }

    /// Saves in place (same ID) and renames the plan days that use this routine.
    private func save() {
        var saved = draft
        saved.name = saved.name.trimmingCharacters(in: .whitespaces)
        saved.exercises = saved.exercises.map { exercise in
            var copy = exercise
            copy.target = exercise.target
            return copy
        }
        store.update { state in
            if let index = state.templates.firstIndex(where: { $0.id == saved.id }) {
                state.templates[index] = saved
            } else {
                state.templates.insert(saved, at: 0)
            }
            guard var program = state.program else { return }
            for index in program.days.indices where program.days[index].templateId == saved.id {
                program.days[index].label = saved.name
            }
            state.program = program
        }
        dismiss()
    }
}
