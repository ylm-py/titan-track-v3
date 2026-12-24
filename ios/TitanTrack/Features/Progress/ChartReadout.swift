import SwiftUI

/// The exact value of the selected bar or dot, above its chart, so a finger never
/// covers the number.
struct ChartReadout: View {
    let title: String
    let detail: String
    let value: String

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(AppFont.body(15, .semibold, relativeTo: .subheadline))
                    .foregroundStyle(Color.ink)
                    .lineLimit(1)
                Text(detail)
                    .font(AppFont.body(13, relativeTo: .caption))
                    .foregroundStyle(Color.muted)
            }
            Spacer(minLength: 0)
            Text(value)
                .font(AppFont.mono(18, .bold, relativeTo: .headline))
                .foregroundStyle(Color.ink)
                .contentTransition(.numericText())
        }
        .accessibilityElement(children: .combine)
    }
}
