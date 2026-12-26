import Charts
import SwiftUI

/// Logged bodyweight over time. Tap near a dot for its exact value.
struct BodyweightChart: View {
    let points: [WeightPoint]
    @State private var selectedDate: Date?

    var body: some View {
        let shown = selectedDate.flatMap(nearestPoint) ?? points.last
        let weights = points.map(\.weight)
        VStack(alignment: .leading, spacing: Theme.spacing) {
            if let shown {
                ChartReadout(
                    title: shown.id == points.last?.id ? "Latest weigh-in" : "Weigh-in",
                    detail: shown.date.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated)),
                    value: WeightFormat.bodyweight(shown.weight)
                )
            }
            Chart(points) { point in
                LineMark(x: .value("Date", point.date), y: .value("Weight", point.weight))
                    .interpolationMethod(.monotone)
                    .lineStyle(StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                    .foregroundStyle(Color.ok)
                PointMark(x: .value("Date", point.date), y: .value("Weight", point.weight))
                    .symbolSize(point.id == shown?.id ? 120 : 50)
                    .foregroundStyle(Color.ok)
                    .accessibilityLabel(point.date.formatted(date: .abbreviated, time: .omitted))
                    .accessibilityValue(WeightFormat.bodyweight(point.weight))
            }
            .chartYScale(domain: (weights.min() ?? 0) - 2 ... (weights.max() ?? 0) + 2)
            .chartXScale(range: .plotDimension(padding: 20))
            .chartXAxis {
                AxisMarks(values: .automatic(desiredCount: 4)) {
                    AxisValueLabel(format: .dateTime.day().month(.abbreviated))
                        .font(AppFont.body(11, relativeTo: .caption2))
                        .foregroundStyle(Color.muted)
                }
            }
            .kilogramAxis()
            .chartGesture { proxy in
                SpatialTapGesture().onEnded { tap in
                    selectedDate = proxy.value(atX: tap.location.x, as: Date.self)
                }
            }
            .frame(height: ChartMetrics.height)
            .sensoryFeedback(.selection, trigger: shown?.id)
        }
    }

    private func nearestPoint(to date: Date) -> WeightPoint? {
        points.min { abs($0.date.timeIntervalSince(date)) < abs($1.date.timeIntervalSince(date)) }
    }
}
