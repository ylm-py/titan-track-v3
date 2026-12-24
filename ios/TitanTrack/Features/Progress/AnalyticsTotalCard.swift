import SwiftUI

struct AnalyticsTotalCard: View {
    let title: String
    let systemImage: String
    let value: String
    var unit = ""
    let tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.smallSpacing) {
            Label(title, systemImage: systemImage)
                .font(AppFont.body(14, .medium, relativeTo: .subheadline))
                .foregroundStyle(Color.muted)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            Text("\(Text(value).font(AppFont.mono(26, .bold, relativeTo: .title)).foregroundStyle(tint)) \(Text(unit).font(AppFont.body(14, relativeTo: .subheadline)).foregroundStyle(Color.faint))")
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
        .frame(maxHeight: .infinity, alignment: .top)
        .card(padding: Theme.spacing)
        .accessibilityElement(children: .combine)
    }
}
