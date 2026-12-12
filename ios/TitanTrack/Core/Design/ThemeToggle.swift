import SwiftUI

/// Switches between the light and dark palettes, like the sun and moon button on
/// the website. The choice is kept on this phone.
struct ThemeToggle: View {
    @AppStorage(AppAppearance.storageKey) private var appearance = AppAppearance.system
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        Button(colorScheme == .dark ? "Light mode" : "Dark mode", systemImage: colorScheme == .dark ? "sun.max" : "moon", action: toggle)
            .labelStyle(.iconOnly)
            .font(.system(size: 17, weight: .medium))
            .foregroundStyle(Color.ink)
            .frame(width: 44, height: 44)
            .background(Color.surface, in: .rect(cornerRadius: Theme.smallCornerRadius))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.smallCornerRadius)
                    .strokeBorder(Color.line, lineWidth: 1)
            }
    }

    private func toggle() {
        appearance = colorScheme == .dark ? .light : .dark
    }
}
