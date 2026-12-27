import SwiftUI

/// The sets of one past workout, with edit and delete.
struct SessionDetailView: View {
    @Environment(StateStore.self) private var store
    @Environment(ExerciseCatalog.self) private var catalog
    @Environment(WorkoutController.self) private var workout
    @Environment(Navigator.self) private var navigator
    @Environment(\.dismiss) private var dismiss
    let sessionID: String
    @State private var isConfirmingDelete = false

    var body: some View {
        if let session = store.state.history.first(where: { $0.id == sessionID }) {
            List {
                Section {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(session.startDate.formatted(.dateTime.weekday(.wide).day().month().hour().minute()))
                        Text("\(session.workingSetCount) working sets · \(session.durationMinutes) min · \(WeightFormat.kilograms(session.volume))")
                    }
                    .font(AppFont.body(15, relativeTo: .subheadline))
                    .foregroundStyle(Color.muted)
                }
                .listRowBackground(Color.surface)
                ForEach(session.exercises) { exercise in
                    Section {
                        let workIDs = exercise.workSets.map(\.id)
                        ForEach(exercise.sets) { set in
                            PastSetRow(number: workIDs.firstIndex(of: set.id).map { $0 + 1 }, set: set)
                        }
                        NavigationLink("Records and past workouts", value: ExerciseRoute(exercise))
                            .font(AppFont.body(15, .medium, relativeTo: .subheadline))
                            .foregroundStyle(Color.brand)
                    } header: {
                        HStack(spacing: 12) {
                            BodyMapPair(levels: catalog.activation(for: exercise.exerciseId, group: exercise.muscleGroup).levels, height: 52)
                            Text(exercise.displayName.plainExerciseName.uppercased())
                                .font(AppFont.display(17, .bold, relativeTo: .headline))
                                .foregroundStyle(Color.brand)
                        }
                    }
                    .listRowBackground(Color.surface)
                }
            }
            .appBackground()
            .navigationTitle(session.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Menu("Options", systemImage: "ellipsis") {
                        Button("Edit workout", systemImage: "pencil") { edit(session) }
                            .disabled(store.state.activeWorkout != nil)
                        Button("Delete workout", systemImage: "trash", role: .destructive) { isConfirmingDelete = true }
                    }
                }
            }
            .confirmationDialog("Delete this workout?", isPresented: $isConfirmingDelete, titleVisibility: .visible) {
                Button("Delete", role: .destructive) { delete(session) }
            } message: {
                Text("It will be removed from your history on all devices.")
            }
        } else {
            ContentUnavailableView("Workout not found", systemImage: "questionmark.circle")
        }
    }

    private func edit(_ session: WorkoutSession) {
        workout.edit(session)
        navigator.openWorkout()
    }

    private func delete(_ session: WorkoutSession) {
        store.update { $0.history.removeAll { $0.id == session.id } }
        dismiss()
    }
}
