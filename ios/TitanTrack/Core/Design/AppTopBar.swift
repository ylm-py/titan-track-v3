import SwiftUI

/// The sticky header from the website: wordmark on the left, theme switch on the right.
struct AppTopBar: View {
    var body: some View {
        HStack {
            Wordmark()
            Spacer()
            ThemeToggle()
        }
        .padding(.horizontal, Theme.spacing)
        .padding(.vertical, 10)
        .background(.ultraThinMaterial)
        .background(Color.surface.opacity(0.8))
        .overlay(alignment: .bottom) {
            Color.line.frame(height: 1)
        }
    }
}
