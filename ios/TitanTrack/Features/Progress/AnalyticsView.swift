import SwiftUI

/// The website's Analytics page (totals, workout volume, muscle group focus and the
/// bodyweight trend) plus the weekly muscle map.
struct AnalyticsView: View {
    @Environment(StateStore.self) private var store
    @Environment(ExerciseCatalog.self) private var catalog

    var body: some View {
        let history = store.state.history
        VStack(alignment: .leading, spacing: 24) {
            PageHeader(title: "Analytics", subtitle: "Track your progress over time.")
            if history.isEmpty {
                EmptyCard(systemImage: "chart.bar", title: "No data yet", message: "Complete some workouts to see your progress charts here.")
            } else {
                AnalyticsTotals(workouts: history.count, volume: WorkoutAnalytics.totalVolume(in: history))
                VolumeChartCard(points: WorkoutAnalytics.volumePoints(in: history))
                WeeklyMusclesCard(history: history)
                MuscleGroupCard(counts: WorkoutAnalytics.muscleGroupCounts(in: history) { catalog.exercise(withID: $0)?.muscleGroup })
            }
            BodyweightCard(points: WorkoutAnalytics.weightPoints(in: store.state.bodyweightLog), profile: store.state.profile)
        }
    }
}
