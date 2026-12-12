import SwiftUI

/// A card heading with an orange icon, like "BODY WEIGHT" on the website.
struct CardTitle: View {
    let title: String
    let systemImage: String

    var body: some View {
        Label {
            Text(title.uppercased())
                .font(AppFont.display(19, .bold, relativeTo: .headline))
                .tracking(0.6)
                .foregroundStyle(Color.ink)
        } icon: {
            Image(systemName: systemImage)
                .foregroundStyle(Color.brand)
        }
        .accessibilityAddTraits(.isHeader)
    }
}
