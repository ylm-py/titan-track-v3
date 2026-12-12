import SwiftUI

/// All routines, with their targets and a way to start one.
struct RoutinesView: View {
    @Environment(StateStore.self) private var store
    @State private var path: [String] = []
    @State private var pendingDeletion: WorkoutTemplate?

    var body: some View {
        NavigationStack(path: $path) {
            List {
                ForEach(store.state.templates) { template in
                    NavigationLink(value: template.id) {
                        RoutineRow(template: template)
                    }
                    .swipeActions {
                        Button("Delete", systemImage: "trash", role: .destructive) {
                            pendingDeletion = template
                        }
                    }
                }
            }
            .overlay {
                if store.state.templates.isEmpty {
                    ContentUnavailableView("No routines", systemImage: "list.bullet.clipboard", description: Text("Create one with the + button."))
                }
            }
            .navigationTitle("Routines")
            .navigationDestination(for: String.self) { id in
                RoutineDetailView(templateID: id)
            }
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button("New routine", systemImage: "plus", action: createRoutine)
                }
            }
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

    private func createRoutine() {
        let template = WorkoutTemplate(name: "New routine")
        store.update { $0.templates.insert(template, at: 0) }
        path.append(template.id)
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
