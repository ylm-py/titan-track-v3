import Foundation

/// Where the user is in the sign-in flow.
enum AuthState: Equatable {
    case loading
    case signedOut
    /// Signed in with email but the address is not verified yet. Firestore rules
    /// refuse unverified accounts, so the app waits here.
    case needsVerification(email: String)
    case signedIn(uid: String, email: String?)
}
