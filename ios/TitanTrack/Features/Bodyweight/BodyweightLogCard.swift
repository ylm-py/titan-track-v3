import SwiftUI

/// The profile's weigh-ins: log one, or tap one of the last five to change it.
struct BodyweightLogCard: View {
    @Environment(StateStore.self) private var store
    @State private var target: WeighInTarget?
    @State private var isEditingGoal = false

    var body: some View {
        let points = WorkoutAnalytics.weightPoints(in: store.state.bodyweightLog)
        VStack(alignment: .leading, spacing: Theme.spacing) {
            CardTitle(title: "Body weight", systemImage: "scalemass")
            Button("Log weight", systemImage: "plus") { target = .new }
                .buttonStyle(.brandFullWidth)
            if points.count > 1 {
                WeightTrendSummary(points: points, goal: store.state.profile?.goalWeight, pace: store.state.profile?.weightPace)
                if store.state.profile != nil {
                    Button("Weight goal and pace", systemImage: "target") { isEditingGoal = true }
                        .buttonStyle(OutlineButtonStyle(tint: .brand))
                }
            }
            if points.isEmpty {
                Text("No weigh-ins yet. Log your weight regularly to see the trend in Progress.")
                    .font(AppFont.body(14, relativeTo: .subheadline))
                    .foregroundStyle(Color.muted)
            } else {
                VStack(spacing: 0) {
                    ForEach(points.suffix(5).reversed()) { point in
                        Button { target = .existing(point) } label: {
                            WeighInRow(point: point)
                        }
                        .buttonStyle(.plain)
                        Divider().overlay(Color.line)
                    }
                    NavigationLink(value: ProfileRoute.weighIns) {
                        HStack {
                            Text("All weigh-ins")
                            Spacer()
                            Text(points.count, format: .number)
                                .foregroundStyle(Color.faint)
                            Image(systemName: "chevron.right")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(Color.faint)
                                .accessibilityHidden(true)
                        }
                        .font(AppFont.body(15, .semibold, relativeTo: .subheadline))
                        .foregroundStyle(Color.brand)
                        .frame(minHeight: 44)
                        .contentShape(.rect)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .card()
        .sheet(item: $target) { WeighInEditor(target: $0) }
        .sheet(isPresented: $isEditingGoal) { WeightGoalEditor(profile: store.state.profile) }
    }
}
