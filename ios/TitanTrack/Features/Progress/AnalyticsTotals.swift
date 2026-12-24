import SwiftUI

/// Total workouts and total volume, side by side.
struct AnalyticsTotals: View {
    let workouts: Int
    let volume: Double

    var body: some View {
        HStack(spacing: Theme.spacing) {
            AnalyticsTotalCard(title: "Total workouts", systemImage: "calendar", value: workouts.formatted(), tint: .ink)
            AnalyticsTotalCard(title: "Total volume", systemImage: "chart.line.uptrend.xyaxis", value: WeightFormat.number(volume, maxDecimals: 0), unit: "kg", tint: .brand)
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}
