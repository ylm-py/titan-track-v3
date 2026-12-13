import SwiftUI

/// The home screen, laid out like the website dashboard: greeting, stat band,
/// today's plan, quick start, routines and recent activity.
struct TodayView: View {
    @Environment(StateStore.self) private var store
    @Environment(WorkoutController.self) private var workout
    @Environment(Navigator.self) private var navigator

    var body: some View {
        NavigationStack {
            TopBarScreen {
                ScrollView {
                    VStack(alignment: .leading, spacing: Theme.sectionSpacing) {
                        if let error = store.syncError {
                            SyncErrorBanner(message: error)
                        }
                        GreetingHeader(name: store.state.profile?.name)
                        StatBand(history: store.state.history)
                        if store.state.program != nil {
                            TodayPlanSection(onStart: start)
                        }
                        QuickStartSection(onStartEmpty: startEmpty)
                        HomeRoutinesSection(onStart: start)
                        RecentActivitySection()
                    }
                    .padding(Theme.spacing)
                }
                .overlay {
                    if store.isLoaded == false {
                        ProgressView()
                    }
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

    private func startEmpty() {
        if store.state.activeWorkout == nil {
            workout.startEmpty()
        }
        navigator.openWorkout()
    }
}
