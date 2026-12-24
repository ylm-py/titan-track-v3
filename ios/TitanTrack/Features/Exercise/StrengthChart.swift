import Charts
import SwiftUI

/// One dot per workout. Tap near a dot for its exact value.
struct StrengthChart: View {
    /// Oldest first.
    let entries: [ExerciseLogEntry]
    let showsReps: Bool
    @State private var selectedDate: Date?

    var body: some View {
        let shown = selectedDate.flatMap(nearestEntry) ?? entries.last
        let values = entries.map(value)
        // Reps get a wider margin, so the axis never shows half a rep.
        let margin = max(showsReps ? 2 : 1, ((values.max() ?? 0) - (values.min() ?? 0)) * 0.2)
        VStack(alignment: .leading, spacing: Theme.spacing) {
            if let shown {
                ChartReadout(
                    title: shown.workoutName,
                    detail: shown.date.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated)),
                    value: text(for: shown)
                )
            }
            Chart(entries) { entry in
                LineMark(x: .value("Date", entry.date), y: .value("Best", value(of: entry)))
                    .interpolationMethod(.monotone)
                    .lineStyle(StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                    .foregroundStyle(Color.brand)
                PointMark(x: .value("Date", entry.date), y: .value("Best", value(of: entry)))
                    .symbolSize(entry.id == shown?.id ? 120 : 50)
                    .foregroundStyle(Color.brand)
                    .accessibilityLabel(entry.date.formatted(date: .abbreviated, time: .omitted))
                    .accessibilityValue(text(for: entry))
            }
            .chartYScale(domain: max(0, (values.min() ?? 0) - margin) ... (values.max() ?? 0) + margin)
            .chartXScale(range: .plotDimension(padding: 20))
            .chartXAxis {
                AxisMarks(values: .automatic(desiredCount: 4)) {
                    AxisValueLabel(format: .dateTime.day().month(.abbreviated), anchor: .top)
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

    private func value(of entry: ExerciseLogEntry) -> Double {
        showsReps ? Double(entry.mostReps) : entry.bestOneRepMax
    }

    private func text(for entry: ExerciseLogEntry) -> String {
        showsReps ? "\(entry.mostReps) reps" : WeightFormat.kilograms(entry.bestOneRepMax)
    }

    private func nearestEntry(to date: Date) -> ExerciseLogEntry? {
        entries.min { abs($0.date.timeIntervalSince(date)) < abs($1.date.timeIntervalSince(date)) }
    }
}
