import Charts
import SwiftUI

/// Kilograms lifted in each of the last 10 workouts. Tap a bar for its exact volume.
struct VolumeChartCard: View {
    let points: [VolumePoint]
    @State private var selectedID: VolumePoint.ID?

    var body: some View {
        if let shown = points.first(where: { $0.id == selectedID }) ?? points.last {
            ChartCard(title: "Workout volume (last 10)", subtitle: "Tap a bar to see its workout") {
                ChartReadout(
                    title: shown.name,
                    detail: shown.date.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated)),
                    value: WeightFormat.kilograms(shown.volume)
                )
                Chart(points) { point in
                    BarMark(
                        x: .value("Workout", point.id),
                        y: .value("Volume", point.volume),
                        width: .fixed(ChartMetrics.barWidth)
                    )
                    .clipShape(.rect(topLeadingRadius: 4, topTrailingRadius: 4))
                    // Mixed, not translucent: the grid must not show through a bar.
                    .foregroundStyle(point.id == shown.id ? Color.brand : Color.brand.mix(with: .surface, by: 0.6))
                    .accessibilityLabel("\(point.name), \(point.date.formatted(date: .abbreviated, time: .omitted))")
                    .accessibilityValue(WeightFormat.kilograms(point.volume))
                }
                .chartXAxis {
                    AxisMarks(values: labelledIDs) { mark in
                        AxisValueLabel {
                            if let id = mark.as(String.self), let point = points.first(where: { $0.id == id }) {
                                Text(point.date, format: .dateTime.day().month(.abbreviated))
                                    .font(AppFont.body(11, relativeTo: .caption2))
                                    .foregroundStyle(Color.muted)
                                    // The last label may reach past its bar instead of being cut.
                                    .fixedSize()
                            }
                        }
                    }
                }
                .kilogramAxis()
                .chartGesture { proxy in
                    SpatialTapGesture().onEnded { tap in
                        selectedID = proxy.value(atX: tap.location.x, as: String.self)
                    }
                }
                .frame(height: ChartMetrics.height)
                .sensoryFeedback(.selection, trigger: selectedID)
            }
        }
    }

    /// Every date up to 6 bars, then every other one so the labels never collide.
    private var labelledIDs: [VolumePoint.ID] {
        let step = points.count > 6 ? 2 : 1
        return points.reversed().enumerated().filter { $0.offset.isMultiple(of: step) }.map(\.element.id)
    }
}
