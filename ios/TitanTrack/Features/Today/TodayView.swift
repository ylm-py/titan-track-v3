import SwiftUI

/// What to do today: the planned routine, "workout done" after training, or a rest day.
struct TodayView: View {
    @Environment(StateStore.self) private var store
    @Environment(WorkoutController.self) private var workout
    @Environment(Navigator.self) private var navigator

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.spacing) {
                    if let error = store.syncError {
                        SyncErrorBanner(message: error)
                    }
                    TodayStatusCard(onStart: start)
                    WeekStripView()
                    TodayStatsView()
                }
                .padding()
            }
            .navigationTitle(Date.now.formatted(.dateTime.weekday(.wide).day().month()))
            .overlay {
                if store.isLoaded == false {
                    ProgressView()
                }
            }
        }
    }

    private func start(_ template: WorkoutTemplate) {
        if store.state.activeWorkout == nil {
            workout.start(template)
        }
        navigator.openWorkout()
    }
}
