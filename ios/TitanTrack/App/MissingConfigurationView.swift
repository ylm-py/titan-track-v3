import SwiftUI

/// Shown when the app was built without GoogleService-Info.plist.
struct MissingConfigurationView: View {
    var body: some View {
        ContentUnavailableView(
            "Firebase is not set up",
            systemImage: "exclamationmark.triangle",
            description: Text("Add ios/TitanTrack/GoogleService-Info.plist (see ios/README.md) and build again.")
        )
    }
}
