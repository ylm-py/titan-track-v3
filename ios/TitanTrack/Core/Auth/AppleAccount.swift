import AuthenticationServices
import FirebaseAuth
import Foundation

/// What Apple returns after a sign-in.
struct AppleAccount {
    let idToken: String
    let nonce: AppleNonce
    /// Apple only sends the name the first time.
    let fullName: PersonNameComponents?
    /// Needed to end Apple's side of the link when the account is deleted.
    let authorizationCode: String?

    init(_ authorization: ASAuthorization, nonce: AppleNonce) throws {
        guard let apple = authorization.credential as? ASAuthorizationAppleIDCredential,
              let token = apple.identityToken.flatMap({ String(data: $0, encoding: .utf8) }) else { throw AuthError.missingToken }
        idToken = token
        self.nonce = nonce
        fullName = apple.fullName
        authorizationCode = apple.authorizationCode.flatMap { String(data: $0, encoding: .utf8) }
    }

    var credential: AuthCredential {
        OAuthProvider.appleCredential(withIDToken: idToken, rawNonce: nonce.raw, fullName: fullName)
    }
}
