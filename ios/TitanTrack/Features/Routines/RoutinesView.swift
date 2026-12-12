import SwiftUI

/// Saved routines as website cards: targets, edit, delete and Start routine.
struct RoutinesView: View {
    @Environment(StateStore.self) private var store
    @Environment(WorkoutController.self) private var workout
    @Environment(Navigator.self) private var navigator
    @State private var editing: WorkoutTemplate?
    @State private var pendingDeletion: WorkoutTemplate?

    var body: some View {
        NavigationStack {
            TopBarScreen {
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        HStack(alignment: .top) {
                            PageHeader(title: "Routines", subtitle: "Your saved workouts, ready to run.")
                            Button("New", systemImage: "plus", action: createRoutine)
                                .buttonStyle(.brand)
                        }
                        if store.state.templates.isEmpty {
                            EmptyCard(systemImage: "list.bullet.clipboard", title: "No routines yet", message: "Save a go-to workout once and start it in a tap.")
                        }
                        ForEach(store.state.templates) { template in
                            RoutineCard(
                                template: template,
                                canStart: store.state.activeWorkout == nil,
                                onStart: { start(template) },
                                onEdit: { editing = template },
                                onDelete: { pendingDeletion = template }
                            )
                        }
                    }
                    .padding(Theme.spacing)
                }
            }
            .sheet(item: $editing, content: RoutineEditorView.init)
            .confirmationDialog(
                "Delete \(pendingDeletion?.name ?? "routine")?",
                isPresented: isConfirmingDeletion,
                titleVisibility: .visible
            ) {
                Button("Delete", role: .destructive, action: deletePending)
            } message: {
                Text("Plan days that use it become rest days. Past workouts stay.")
            }
        }
    }

    private var isConfirmingDeletion: Binding<Bool> {
        Binding { pendingDeletion != nil } set: { if $0 == false { pendingDeletion = nil } }
    }

    private func start(_ template: WorkoutTemplate) {
        workout.start(template)
        navigator.openWorkout()
    }

    private func createRoutine() {
        editing = WorkoutTemplate(name: "")
    }

    private func deletePending() {
        guard let template = pendingDeletion else { return }
        store.update { state in
            state.templates.removeAll { $0.id == template.id }
            guard var program = state.program else { return }
            for index in program.days.indices where program.days[index].templateId == template.id {
                program.days[index].templateId = nil
                program.days[index].label = "Rest"
            }
            state.program = program
        }
        pendingDeletion = nil
    }
}
