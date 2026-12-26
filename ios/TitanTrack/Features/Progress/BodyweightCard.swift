import SwiftUI

/// The bodyweight trend, or how to get one: a line needs at least two weigh-ins.
struct BodyweightCard: View {
    let points: [WeightPoint]
    @State private var target: WeighInTarget?

    var body: some View {
        ChartCard(title: "Body weight trend") {
            if points.count > 1 {
                BodyweightChart(points: points)
            } else {
                Text("Two weigh-ins start the trend. Forgot a day? You can log it afterwards.")
                    .font(AppFont.body(15, relativeTo: .subheadline))
                    .foregroundStyle(Color.muted)
            }
            Button("Log weight", systemImage: "plus") { target = .new }
                .buttonStyle(OutlineButtonStyle(tint: .brand))
        }
        .sheet(item: $target) { WeighInEditor(target: $0) }
    }
}
