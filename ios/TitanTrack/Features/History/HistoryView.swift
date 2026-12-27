import SwiftUI

/// Past workouts as website cards with share, edit and delete. Shown inside the
/// Progress tab, which provides the scroll view and the navigation stack.
struct HistoryView: View {
    @Environment(StateStore.self) private var store
    @Environment(WorkoutController.self) private var workout
    @Environment(Navigator.self) private var navigator
    @State private var pendingDeletion: WorkoutSession?
    @State private var isAddingPast = false

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.spacing) {
            PageHeader(title: "Workout history", subtitle: "Review, edit, or delete your past sessions.")
                .padding(.bottom, Theme.smallSpacing)
            Button("Add past workout", systemImage: "plus") { isAddingPast = true }
                .buttonStyle(OutlineButtonStyle(tint: .brand))
                .disabled(store.state.activeWorkout != nil)
                .opacity(store.state.activeWorkout == nil ? 1 : 0.5)
            if store.state.history.isEmpty {
                EmptyCard(systemImage: "dumbbell", title: "No workouts logged yet.", message: "Finished workouts show up here.")
            }
            ForEach(sortedHistory) { session in
                HistoryCard(
                    session: session,
                    canEdit: store.state.activeWorkout == nil,
                    onEdit: { edit(session) },
                    onDelete: { pendingDeletion = session }
                )
            }
        }
        .sheet(isPresented: $isAddingPast) { PastWorkoutStartView(onPick: logPast) }
        .confirmationDialog("Delete this workout?", isPresented: isConfirmingDeletion, titleVisibility: .visible) {
            Button("Delete", role: .destructive, action: deletePending)
        } message: {
            Text("It will be removed from your history on all devices.")
        }
    }

    private var sortedHistory: [WorkoutSession] {
        store.state.history.sorted { $0.startDate > $1.startDate }
    }

    private var isConfirmingDeletion: Binding<Bool> {
        Binding { pendingDeletion != nil } set: { if $0 == false { pendingDeletion = nil } }
    }

    private func edit(_ session: WorkoutSession) {
        workout.edit(session)
        navigator.openWorkout()
    }

    private func logPast(_ template: WorkoutTemplate?, on day: Date) {
        workout.logPast(template, on: day)
        navigator.openWorkout()
    }

    private func deletePending() {
        guard let session = pendingDeletion else { return }
        store.update { $0.history.removeAll { $0.id == session.id } }
        pendingDeletion = nil
    }
}
