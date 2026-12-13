import SwiftUI

/// TITANTRACK with the orange dumbbell tile, as in the website header.
struct Wordmark: View {
    var body: some View {
        HStack(spacing: Theme.smallSpacing) {
            Image(systemName: "dumbbell.fill")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(Color.onBrand)
                .frame(width: 36, height: 36)
                .background(Color.brand, in: .rect(cornerRadius: Theme.smallCornerRadius))
            Text("\(Text("TITAN").foregroundStyle(Color.ink))\(Text("TRACK").foregroundStyle(Color.brand))")
                .font(AppFont.display(26, .extraBold, relativeTo: .title2))
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("TitanTrack")
        .accessibilityAddTraits(.isHeader)
    }
}
