import Charts
import SwiftUI

/// The left axis of the weight charts: hairline grid and rounded labels ("1.5k").
struct KilogramAxisModifier: ViewModifier {
    func body(content: Content) -> some View {
        content.chartYAxis {
            AxisMarks(position: .leading, values: .automatic(desiredCount: 4)) { mark in
                AxisGridLine(stroke: StrokeStyle(lineWidth: 1))
                    .foregroundStyle(Color.line)
                AxisValueLabel {
                    if let value = mark.as(Double.self) {
                        Text(WeightFormat.compact(value))
                            .font(AppFont.mono(11, .medium, relativeTo: .caption2))
                            .foregroundStyle(Color.muted)
                    }
                }
            }
        }
    }
}

extension View {
    func kilogramAxis() -> some View {
        modifier(KilogramAxisModifier())
    }
}
