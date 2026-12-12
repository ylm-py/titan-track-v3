import SwiftUI

/// The centred empty state used on the website ("No routines yet.").
struct EmptyCard: View {
    let systemImage: String
    let title: String
    let message: String

    var body: some View {
        VStack(spacing: Theme.smallSpacing) {
            Image(systemName: systemImage)
                .font(.system(size: 30))
                .foregroundStyle(Color.faint)
                .accessibilityHidden(true)
            Text(title)
                .font(AppFont.body(16, .medium))
                .foregroundStyle(Color.muted)
            Text(message)
                .font(AppFont.body(14, relativeTo: .subheadline))
                .foregroundStyle(Color.faint)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .card(padding: 28)
    }
}
