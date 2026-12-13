import SwiftUI

/// A short warning when the cloud sync fails.
struct SyncErrorBanner: View {
    let message: String

    var body: some View {
        Label(message, systemImage: "exclamationmark.icloud")
            .font(AppFont.body(14, .medium, relativeTo: .footnote))
            .foregroundStyle(Color.warn)
            .card(fill: Color.warn.opacity(0.1), border: Color.warn.opacity(0.3), padding: Theme.spacing)
    }
}
