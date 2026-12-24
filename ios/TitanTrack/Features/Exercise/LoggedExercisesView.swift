import SwiftUI

/// Every exercise you ever logged, the most recent first. Shown inside the Progress tab,
/// which provides the scroll view and the navigation stack.
struct LoggedExercisesView: View {
    @Environment(StateStore.self) private var store

    var body: some View {
        let exercises = WorkoutHistory.loggedExercises(in: store.state.history)
        VStack(alignment: .leading, spacing: Theme.spacing) {
            PageHeader(title: "Exercises", subtitle: "Records and progress for each exercise.")
                .padding(.bottom, Theme.smallSpacing)
            if exercises.isEmpty {
                EmptyCard(systemImage: "dumbbell", title: "No exercises logged yet.", message: "They show up here after your first workout.")
            }
            ForEach(exercises) { exercise in
                NavigationLink(value: ExerciseRoute(exercise)) {
                    LoggedExerciseRow(exercise: exercise, history: ExerciseHistory(exerciseID: exercise.exerciseId, sessions: store.state.history))
                }
                .buttonStyle(.plain)
            }
        }
    }
}
