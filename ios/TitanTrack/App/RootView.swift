import SwiftUI

/// Picks the screen for the sign-in state and connects the data for the signed-in user.
struct RootView: View {
    @Environment(AuthService.self) private var auth
    @Environment(StateStore.self) private var store
    @Environment(WorkoutController.self) private var workout
    @Environment(Navigator.self) private var navigator
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.appServices) private var services
    @AppStorage(AppAppearance.storageKey) private var appearance = AppAppearance.system

    var body: some View {
        VStack {
            switch auth.state {
            case .loading:
                ProgressView()
            case .signedOut:
                SignInView()
            case .needsVerification(let email):
                VerifyEmailView(email: email)
            case .signedIn:
                MainTabView()
            }
        }
        .task { auth.start() }
        .onChange(of: auth.state, initial: true) { _, newState in
            connect(for: newState)
        }
        .onChange(of: scenePhase) { _, phase in
            sceneChanged(to: phase)
        }
        .onOpenURL(perform: open)
        .tint(Color.brand)
        .preferredColorScheme(appearance.colorScheme)
    }

    private func connect(for state: AuthState) {
        if case .signedIn(let uid, _) = state {
            store.connect(uid: uid)
        } else {
            store.disconnect()
        }
    }

    private func sceneChanged(to phase: ScenePhase) {
        switch phase {
        case .background:
            Task { await store.saveNow() }
        case .active:
            workout.restore()
            if store.isLoaded { services?.rescheduleReminders() }
        default:
            break
        }
    }

    private func open(_ url: URL) {
        if url.scheme == "titantrack" {
            navigator.handle(url)
        } else {
            auth.handle(url)
        }
    }
}
