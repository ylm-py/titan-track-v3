import AuthenticationServices
import SwiftUI

/// Apple's own button, with the app's height and corners.
struct AppleSignInButton: View {
    @Environment(\.colorScheme) private var colorScheme
    @State private var nonce = AppleNonce()
    let onAccount: (AppleAccount) -> Void
    let onError: (any Error) -> Void

    var body: some View {
        SignInWithAppleButton(.continue) { request in
            nonce = AppleNonce()
            request.requestedScopes = [.fullName, .email]
            request.nonce = nonce.hash
        } onCompletion: { result in
            do {
                onAccount(try AppleAccount(result.get(), nonce: nonce))
            } catch {
                onError(error)
            }
        }
        .signInWithAppleButtonStyle(colorScheme == .dark ? .white : .black)
        // The style is only read once, so a theme change needs a new button.
        .id(colorScheme)
        .frame(height: 52)
        .clipShape(.rect(cornerRadius: Theme.mediumCornerRadius))
    }
}
