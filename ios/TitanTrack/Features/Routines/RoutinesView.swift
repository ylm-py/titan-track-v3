import SwiftUI

/// The saved routines. A card opens the routine's page, and its exercises open theirs.
struct RoutinesView: View {
    @Environment(StateStore.self) private var store
    @Environment(WorkoutController.self) private var workout
    @Environment(Navigator.self) private var navigator
    @State private var editing: WorkoutTemplate?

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
                            RoutineCard(template: template) { start(template) }
                        }
                    }
                    .padding(Theme.spacing)
                }
            }
            .sheet(item: $editing, content: RoutineEditorView.init)
            .navigationDestination(for: RoutineRoute.self) { route in
                RoutineDetailView(id: route.id, onStart: start)
            }
            .navigationDestination(for: ExerciseRoute.self) { route in
                ExerciseDetailView(route: route)
            }
        }
    }

    private func start(_ template: WorkoutTemplate) {
        workout.start(template)
        navigator.openWorkout()
    }

    private func createRoutine() {
        editing = WorkoutTemplate(name: "")
    }
}
