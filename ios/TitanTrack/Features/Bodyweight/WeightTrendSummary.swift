import SwiftUI

/// "+0.38 kg per week" against the target pace, and when the goal is reached at that rate.
struct WeightTrendSummary: View {
    let points: [WeightPoint]
    let goal: Double?
    let pace: WeightPace?

    var body: some View {
        if let trend = WeightTrend(points: points) {
            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Text("\(Text(WeightFormat.change(trend.kilogramsPerWeek)).font(AppFont.mono(18, .bold, relativeTo: .headline)).foregroundStyle(Color.ink)) kg per week")
                        .frame(maxWidth: .infinity, alignment: .leading)
                    if let pace {
                        let status = trend.status(for: pace)
                        Label(title(of: status), systemImage: status == .onTrack ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
                            .font(AppFont.body(14, .semibold, relativeTo: .subheadline))
                            .foregroundStyle(status == .onTrack ? Color.ok : Color.brand)
                    }
                }
                Text(detail(for: trend))
                    .font(AppFont.body(13, relativeTo: .caption))
            }
            .font(AppFont.body(15, relativeTo: .subheadline))
            .foregroundStyle(Color.muted)
            .accessibilityElement(children: .combine)
        } else {
            Text("Three weigh-ins over at least a week show your weekly rate.")
                .font(AppFont.body(13, relativeTo: .caption))
                .foregroundStyle(Color.muted)
        }
    }

    private func title(of status: WeightTrend.Status) -> String {
        switch status {
        case .onTrack: "On track"
        case .tooSlow: "Too slow"
        case .tooFast: "Too fast"
        case .driftingUp: "Going up"
        case .driftingDown: "Going down"
        }
    }

    private func detail(for trend: WeightTrend) -> String {
        var parts = ["Last 4 weeks"]
        if let pace {
            parts.append("target \(WeightFormat.change(pace.min)) to \(WeightFormat.change(pace.max))")
        }
        if let goal, goal > 0, let date = trend.goalDate(for: goal) {
            parts.append("\(WeightFormat.number(goal, maxDecimals: 2)) kg around \(date.formatted(.dateTime.day().month(.abbreviated).year()))")
        }
        return parts.joined(separator: " · ")
    }
}
