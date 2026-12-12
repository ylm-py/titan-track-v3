import SwiftUI

struct StatCell: View {
    let title: String
    let value: Int
    let systemImage: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Image(systemName: systemImage)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Color.brand)
                .accessibilityHidden(true)
            Text(value, format: .number)
                .font(AppFont.mono(30, .semibold, relativeTo: .title))
                .foregroundStyle(Color.ink)
                .contentTransition(.numericText())
                .padding(.top, 2)
            Text(title.uppercased())
                .font(AppFont.body(11, .semibold, relativeTo: .caption))
                .tracking(0.5)
                .foregroundStyle(Color.faint)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .padding(Theme.spacing)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.surface)
        .accessibilityElement(children: .combine)
    }
}
