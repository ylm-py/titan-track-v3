import SwiftUI

/// Google's logo on a bordered button, as its sign-in branding asks.
struct GoogleButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(.googleLogo)
                    .accessibilityHidden(true)
                Text(title)
            }
            .font(AppFont.body(17, .semibold, relativeTo: .headline))
            .foregroundStyle(Color.ink)
            .frame(maxWidth: .infinity, minHeight: 52)
            .background(Color.surface, in: .rect(cornerRadius: Theme.mediumCornerRadius))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.mediumCornerRadius).strokeBorder(Color.line, lineWidth: 1)
            }
        }
        .buttonStyle(.press)
    }
}
