#if DEBUG && targetEnvironment(simulator)
import SwiftUI

/// Opens the demo account. Debug builds in the simulator only.
struct DemoSignInButton: View {
    @Environment(AuthService.self) private var auth
    @Environment(ExerciseCatalog.self) private var catalog

    var body: some View {
        Button("Use demo account", systemImage: "hammer", action: signIn)
            .buttonStyle(OutlineButtonStyle(dashed: true))
    }

    private func signIn() {
        catalog.useDemoExercises()
        auth.signInToDemo()
    }
}
#endif
