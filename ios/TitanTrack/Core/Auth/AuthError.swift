import Foundation

enum AuthError: LocalizedError {
    case missingConfiguration
    case noWindow
    case missingToken

    var errorDescription: String? {
        switch self {
        case .missingConfiguration: "Firebase is not configured. Add GoogleService-Info.plist and rebuild."
        case .noWindow: "Could not show the Google sign-in screen."
        case .missingToken: "Google did not return a sign-in token. Try again."
        }
    }
}
