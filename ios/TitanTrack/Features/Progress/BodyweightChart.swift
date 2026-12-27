import Charts
import SwiftUI

/// Logged bodyweight over time with the goal as a dashed line and the target pace as a
/// shaded band. Tap near a dot for its exact value.
struct BodyweightChart: View {
    let points: [WeightPoint]
    let trend: WeightTrend?
    let goal: Double?
    let pace: WeightPace?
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
            Chart {
                if let trend, let pace {
                    ForEach([trend.start, trend.end], id: \.self) { date in
                        let weeks = date.timeIntervalSince(trend.start) / (7 * 86_400)
                        AreaMark(
                            x: .value("Date", date),
                            yStart: .value("Slowest", trend.startWeight + pace.min * weeks),
                            yEnd: .value("Fastest", trend.startWeight + pace.max * weeks)
                        )
                        .foregroundStyle(Color.brand.opacity(0.18))
                        .accessibilityHidden(true)
                    }
                }
                if let goal = shownGoal {
                    RuleMark(y: .value("Goal", goal))
                        .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
                        .foregroundStyle(Color.brand)
                        .annotation(position: goal >= (weights.max() ?? 0) ? .bottom : .top, alignment: .leading) {
                            Text("Goal \(WeightFormat.number(goal, maxDecimals: 2)) kg")
                                .font(AppFont.body(12, .semibold, relativeTo: .caption))
                                .foregroundStyle(Color.brand)
                        }
                }
                ForEach(points) { point in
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
            }
            .chartYScale(domain: domain(of: weights))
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

    /// A goal far away would press the whole line flat, so it is only drawn within 15 kg.
    private var shownGoal: Double? {
        guard let goal, let last = points.last, abs(goal - last.weight) <= 15 else { return nil }
        return goal
    }

    private func domain(of weights: [Double]) -> ClosedRange<Double> {
        let all = weights + [shownGoal].compactMap(\.self)
        return (all.min() ?? 0) - 1.5 ... (all.max() ?? 0) + 1.5
    }

    private func nearestPoint(to date: Date) -> WeightPoint? {
        points.min { abs($0.date.timeIntervalSince(date)) < abs($1.date.timeIntervalSince(date)) }
    }
}
