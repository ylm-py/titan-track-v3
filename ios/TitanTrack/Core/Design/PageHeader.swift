import SwiftUI

/// A page title in the website style: orange eyebrow, big condensed capitals and an
/// optional line of muted text.
struct PageHeader: View {
    var eyebrow: String?
    let title: String
    var subtitle: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            if let eyebrow {
                Eyebrow(text: eyebrow)
            }
            Text(title.uppercased())
                .font(AppFont.display(36, .extraBold, relativeTo: .largeTitle))
                .foregroundStyle(Color.ink)
                .lineSpacing(-4)
                .accessibilityAddTraits(.isHeader)
            if let subtitle {
                Text(subtitle)
                    .font(AppFont.body(16))
                    .foregroundStyle(Color.muted)
                    .padding(.top, 4)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
