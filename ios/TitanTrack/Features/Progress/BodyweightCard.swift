import SwiftUI

/// The bodyweight trend against the goal, or how to get one: a line needs at least two
/// weigh-ins.
struct BodyweightCard: View {
    let points: [WeightPoint]
    let profile: UserProfile?
    @State private var target: WeighInTarget?
    @State private var isEditingGoal = false

    var body: some View {
        ChartCard(title: "Body weight trend") {
            if points.count > 1 {
                BodyweightChart(points: points, trend: WeightTrend(points: points), goal: goal, pace: profile?.weightPace)
                WeightTrendSummary(points: points, goal: goal, pace: profile?.weightPace)
            } else {
                Text("Two weigh-ins start the trend. Forgot a day? You can log it afterwards.")
                    .font(AppFont.body(15, relativeTo: .subheadline))
                    .foregroundStyle(Color.muted)
            }
            HStack(spacing: Theme.smallSpacing) {
                Button("Log weight", systemImage: "plus") { target = .new }
                if profile != nil {
                    Button("Goal", systemImage: "target") { isEditingGoal = true }
                }
            }
            .buttonStyle(OutlineButtonStyle(tint: .brand))
        }
        .sheet(item: $target) { WeighInEditor(target: $0) }
        .sheet(isPresented: $isEditingGoal) { WeightGoalEditor(profile: profile) }
    }

    private var goal: Double? {
        profile.flatMap { $0.goalWeight > 0 ? $0.goalWeight : nil }
    }
}
