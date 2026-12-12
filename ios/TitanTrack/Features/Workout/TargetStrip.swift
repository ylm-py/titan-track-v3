import SwiftUI

struct TargetStrip: View {
    let text: String

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Theme.smallSpacing) {
            Text("TARGET")
                .font(AppFont.body(12, .semibold, relativeTo: .caption))
                .tracking(0.5)
                .foregroundStyle(Color.brand)
            Text(text)
                .font(AppFont.body(15, relativeTo: .subheadline))
                .foregroundStyle(Color.ink)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, Theme.spacing)
        .padding(.vertical, Theme.smallSpacing)
        .background(Color.brand.opacity(0.05))
    }
}
