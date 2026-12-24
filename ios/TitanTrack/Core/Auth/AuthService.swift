import FirebaseAuth
import FirebaseCore
import GoogleSignIn
import SwiftUI

/// Firebase sign-in with Google or email, using the same accounts as the web app.
@Observable
final class AuthService {
    private(set) var state: AuthState = .loading
    @ObservationIgnored private var listener: AuthStateDidChangeListenerHandle?

    func start() {
        guard listener == nil else { return }
        listener = Auth.auth().addStateDidChangeListener { [weak self] _, user in
            self?.apply(user)
        }
    }

    func signInWithGoogle() async throws {
        guard let clientID = FirebaseApp.app()?.options.clientID else { throw AuthError.missingConfiguration }
        GIDSignIn.sharedInstance.configuration = GIDConfiguration(clientID: clientID)
        guard let presenter = Self.topViewController() else { throw AuthError.noWindow }

        let result = try await GIDSignIn.sharedInstance.signIn(withPresenting: presenter)
        guard let idToken = result.user.idToken?.tokenString else { throw AuthError.missingToken }
        let credential = GoogleAuthProvider.credential(
            withIDToken: idToken,
            accessToken: result.user.accessToken.tokenString
        )
        let authResult = try await Auth.auth().signIn(with: credential)
        apply(authResult.user)
    }

    func signIn(email: String, password: String) async throws {
        let result = try await Auth.auth().signIn(withEmail: email, password: password)
        apply(result.user)
    }

    func createAccount(email: String, password: String) async throws {
        let result = try await Auth.auth().createUser(withEmail: email, password: password)
        try await result.user.sendEmailVerification()
        apply(result.user)
    }

    func sendPasswordReset(email: String) async throws {
        try await Auth.auth().sendPasswordReset(withEmail: email)
    }

    func resendVerification() async throws {
        try await Auth.auth().currentUser?.sendEmailVerification()
    }

    /// Checks again whether the email was verified (after the user taps the link).
    func refreshVerification() async throws {
        guard let user = Auth.auth().currentUser else { return }
        try await user.reload()
        // The ID token carries the verified flag that Firestore rules read.
        _ = try await user.getIDTokenResult(forcingRefresh: true)
        apply(Auth.auth().currentUser)
    }

    func signOut() throws {
        GIDSignIn.sharedInstance.signOut()
        try Auth.auth().signOut()
        apply(nil)
    }

    #if DEBUG && targetEnvironment(simulator)
    /// Local only: Firebase never hears about this account.
    func signInToDemo() {
        state = .signedIn(uid: DemoAccount.uid, email: DemoAccount.email)
    }
    #endif

    func handle(_ url: URL) {
        GIDSignIn.sharedInstance.handle(url)
    }

    private func apply(_ user: User?) {
        guard let user else {
            state = .signedOut
            return
        }
        let usesPassword = user.providerData.contains { $0.providerID == EmailAuthProviderID }
        if usesPassword, user.isEmailVerified == false {
            state = .needsVerification(email: user.email ?? "")
        } else {
            state = .signedIn(uid: user.uid, email: user.email)
        }
    }

    /// Google Sign-In needs a UIKit view controller to present from; SwiftUI has no
    /// public way to provide one, so this is the one place the app reaches into UIKit.
    private static func topViewController() -> UIViewController? {
        let window = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows)
            .first(where: \.isKeyWindow)
        var controller = window?.rootViewController
        while let presented = controller?.presentedViewController {
            controller = presented
        }
        return controller
    }
}
