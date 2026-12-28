import AuthenticationServices
import Foundation
import GoogleSignIn

enum AuthError: LocalizedError {
    case missingConfiguration
    case noWindow
    case missingToken

    var errorDescription: String? {
        switch self {
        case .missingConfiguration: "Firebase is not configured. Add GoogleService-Info.plist and rebuild."
        case .noWindow: "Could not show the sign-in screen."
        case .missingToken: "No sign-in token came back. Try again."
        }
    }

    /// The text to show, or nil when the user closed the Apple or Google window themselves.
    static func message(for error: any Error) -> String? {
        if let error = error as? ASAuthorizationError, error.code == .canceled { return nil }
        if let error = error as? GIDSignInError, error.code == .canceled { return nil }
        return error.localizedDescription
    }
}
