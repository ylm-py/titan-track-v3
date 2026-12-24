import SwiftUI

/// A titled card around a chart.
struct ChartCard<Content: View>: View {
    let title: String
    var subtitle: String?
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.spacing) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title.uppercased())
                    .font(AppFont.display(20, .bold, relativeTo: .headline))
                    .tracking(0.6)
                    .foregroundStyle(Color.ink)
                    .accessibilityAddTraits(.isHeader)
                if let subtitle {
                    Text(subtitle)
                        .font(AppFont.body(13, relativeTo: .caption))
                        .foregroundStyle(Color.muted)
                }
            }
            content
        }
        .card()
    }
}
