import SwiftUI

/// A short warning when the cloud sync fails.
struct SyncErrorBanner: View {
    let message: String

    var body: some View {
        Label(message, systemImage: "exclamationmark.icloud")
            .font(.footnote)
            .foregroundStyle(.orange)
            .card()
    }
}
