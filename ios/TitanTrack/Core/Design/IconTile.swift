import SwiftUI

/// The tinted rounded square that holds an icon on the website's cards.
struct IconTile: View {
    let systemImage: String
    var tint: Color = .brand
    var filled = false

    var body: some View {
        Image(systemName: systemImage)
            .font(.system(size: 22, weight: .medium))
            .foregroundStyle(filled ? Color.onBrand : tint)
            .frame(width: 48, height: 48)
            .background(filled ? Color.onBrand.opacity(0.2) : tint.opacity(0.15), in: .rect(cornerRadius: Theme.mediumCornerRadius))
            .accessibilityHidden(true)
    }
}
