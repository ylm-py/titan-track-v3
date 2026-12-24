import Charts
import SwiftUI

/// How the completed sets split over the muscle groups. The list under the ring
/// carries the exact numbers.
struct MuscleGroupCard: View {
    let counts: [MuscleGroupCount]

    var body: some View {
        let total = counts.reduce(0) { $0 + $1.sets }
        if total > 0 {
            ChartCard(title: "Muscle group focus", subtitle: "Based on completed sets") {
                Chart(counts) { count in
                    SectorMark(
                        angle: .value("Sets", count.sets),
                        innerRadius: .ratio(0.7),
                        angularInset: 1.5
                    )
                    .cornerRadius(3)
                    .foregroundStyle(count.group.color)
                    .accessibilityLabel(count.group.rawValue)
                    .accessibilityValue("\(count.sets) sets")
                }
                .chartLegend(.hidden)
                .frame(height: ChartMetrics.donutSize)
                .overlay {
                    VStack(spacing: 0) {
                        Text(total, format: .number)
                            .font(AppFont.mono(28, .bold, relativeTo: .title))
                            .foregroundStyle(Color.ink)
                        Text("SETS")
                            .font(AppFont.body(12, .semibold, relativeTo: .caption))
                            .tracking(0.8)
                            .foregroundStyle(Color.faint)
                    }
                    .accessibilityElement(children: .combine)
                }
                VStack(spacing: Theme.smallSpacing) {
                    ForEach(counts) { count in
                        MuscleGroupLegendRow(count: count, total: total)
                    }
                }
            }
        }
    }
}
