import SwiftUI

/// A routine's exercises with their targets.
struct RoutineDetailView: View {
    @Environment(StateStore.self) private var store
    @Environment(WorkoutController.self) private var workout
    @Environment(Navigator.self) private var navigator
    let templateID: String
    @State private var isEditing = false

    var body: some View {
        if let template = store.state.template(withID: templateID) {
            List {
                Section {
                    Button("Start workout", systemImage: "play.fill") { start(template) }
                        .disabled(store.state.activeWorkout != nil)
                }
                Section("Exercises") {
                    ForEach(template.exercises) { exercise in
                        TemplateExerciseRow(exercise: exercise)
                    }
                }
            }
            .navigationTitle(template.name)
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button("Edit") { isEditing = true }
                }
            }
            .sheet(isPresented: $isEditing) {
                RoutineEditorView(template: template)
            }
        } else {
            ContentUnavailableView("Routine deleted", systemImage: "trash")
        }
    }

    private func start(_ template: WorkoutTemplate) {
        workout.start(template)
        navigator.openWorkout()
    }
}
