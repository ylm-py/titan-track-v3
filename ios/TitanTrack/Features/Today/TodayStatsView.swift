import SwiftUI

/// Small numbers that keep the bulk honest: sessions this week and bodyweight.
struct TodayStatsView: View {
    @Environment(StateStore.self) private var store

    var body: some View {
        let state = store.state
        HStack(spacing: Theme.spacing) {
            StatTile(title: "This week", value: "\(WorkoutHistory.workoutsThisWeek(in: state.history))", unit: "workouts")
            if let profile = state.profile {
                StatTile(title: "Bodyweight", value: profile.weight.formatted(.number.precision(.fractionLength(0...1))), unit: "→ \(profile.goalWeight.formatted()) kg")
            }
        }
    }
}
