import SwiftUI

/// The orange button: condensed capitals on brand colour, shrinking a little when
/// pressed like the website's `.press` class.
struct BrandButtonStyle: ButtonStyle {
    var fill: Color = .brand
    var foreground: Color = .onBrand
    var fullWidth = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(AppFont.display(17, .bold, relativeTo: .headline))
            .textCase(.uppercase)
            .tracking(0.6)
            .foregroundStyle(foreground)
            .padding(.horizontal, Theme.spacing)
            .frame(minHeight: 44)
            .frame(maxWidth: fullWidth ? .infinity : nil)
            .background(configuration.isPressed ? Color.brandStrong : fill, in: .rect(cornerRadius: Theme.mediumCornerRadius))
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

extension ButtonStyle where Self == BrandButtonStyle {
    static var brand: BrandButtonStyle { BrandButtonStyle() }
    static var brandFullWidth: BrandButtonStyle { BrandButtonStyle(fullWidth: true) }
}
