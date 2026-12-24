import SwiftUI

/// The Progress tab: charts, each exercise, or the list of past workouts.
struct ProgressScreen: View {
    @Environment(Navigator.self) private var navigator

    var body: some View {
        @Bindable var navigator = navigator
        NavigationStack {
            TopBarScreen {
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        ProgressSectionPicker(selection: $navigator.progressSection)
                        switch navigator.progressSection {
                        case .analytics: AnalyticsView()
                        case .exercises: LoggedExercisesView()
                        case .history: HistoryView()
                        }
                    }
                    .padding(Theme.spacing)
                }
            }
            .navigationDestination(for: String.self) { id in
                SessionDetailView(sessionID: id)
            }
            .navigationDestination(for: ExerciseRoute.self) { route in
                ExerciseDetailView(route: route)
            }
        }
    }
}
