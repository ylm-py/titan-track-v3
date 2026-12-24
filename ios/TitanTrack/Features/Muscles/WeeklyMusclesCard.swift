import SwiftUI

/// Which muscles a week trained: a heat map, its scale and the exact sets per muscle.
struct WeeklyMusclesCard: View {
    @Environment(ExerciseCatalog.self) private var catalog
    let history: [WorkoutSession]
    @State private var weeksBack = 0

    var body: some View {
        let week = WorkoutAnalytics.week(back: weeksBack)
        let load = catalog.load(of: WorkoutAnalytics.sessions(in: history, during: week))
        let ranked = load.ranked
        ChartCard(title: "Muscles trained", subtitle: "Sets in 7 days. Helper muscles count half.") {
            WeekStepper(week: week, weeksBack: $weeksBack, oldest: WorkoutAnalytics.oldestWeek(in: history))
            BodyMapPair(levels: load.weeklyLevels, height: 300)
                .frame(maxWidth: .infinity)
            MuscleScaleLegend()
            if ranked.isEmpty {
                Text("No sets logged in these 7 days.")
                    .font(AppFont.body(15, relativeTo: .subheadline))
                    .foregroundStyle(Color.muted)
            } else {
                VStack(spacing: 10) {
                    ForEach(ranked) { entry in
                        MuscleSetsRow(entry: entry, most: ranked[0].sets)
                    }
                }
            }
        }
        .sensoryFeedback(.selection, trigger: weeksBack)
    }
}
