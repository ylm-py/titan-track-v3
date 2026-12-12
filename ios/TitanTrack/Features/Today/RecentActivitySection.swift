import SwiftUI

/// "RECENT ACTIVITY": the last three workouts.
struct RecentActivitySection: View {
    @Environment(StateStore.self) private var store
    @Environment(Navigator.self) private var navigator

    var body: some View {
        let recent = Array(store.state.history.sorted { $0.startDate > $1.startDate }.prefix(3))
        VStack(alignment: .leading, spacing: Theme.spacing) {
            SectionTitle(title: "Recent activity", actionTitle: "View all", action: openHistory)
            if recent.isEmpty {
                EmptyCard(systemImage: "clock.arrow.circlepath", title: "No workouts logged yet.", message: "Start a workout to build your history.")
            } else {
                VStack(spacing: 12) {
                    ForEach(recent) { session in
                        Button(action: openHistory) {
                            RecentWorkoutRow(session: session)
                        }
                        .buttonStyle(.press)
                    }
                }
            }
        }
    }

    private func openHistory() {
        navigator.selectedTab = .history
    }
}
