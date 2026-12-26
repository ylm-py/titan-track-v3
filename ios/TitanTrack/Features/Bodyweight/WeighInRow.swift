import SwiftUI

/// A weigh-in: its day, the change since the one before, and the weight.
struct WeighInRow: View {
    let point: WeightPoint

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(day)
                .font(AppFont.body(15, relativeTo: .subheadline))
                .foregroundStyle(Color.muted)
                .frame(maxWidth: .infinity, alignment: .leading)
            if let change = point.change {
                Text(WeightFormat.change(change))
                    .font(AppFont.mono(13, relativeTo: .caption))
                    .foregroundStyle(Color.faint)
                    .accessibilityLabel("Change \(WeightFormat.change(change)) kilograms")
            }
            Text(WeightFormat.bodyweight(point.weight))
                .font(AppFont.mono(16, .bold, relativeTo: .body))
                .foregroundStyle(Color.ink)
        }
        .frame(minHeight: 44)
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
        .accessibilityHint("Edits this weigh-in")
    }

    private var day: String {
        let isThisYear = Calendar.current.isDate(point.date, equalTo: .now, toGranularity: .year)
        let format = Date.FormatStyle.dateTime.weekday(.abbreviated).day().month(.abbreviated)
        return point.date.formatted(isThisYear ? format : format.year())
    }
}
