import SwiftUI

/// Waits for the user to tap the link in the verification email.
struct VerifyEmailView: View {
    @Environment(AuthService.self) private var auth
    let email: String
    @State private var message: String?
    @State private var isDeleting = false

    var body: some View {
        ContentUnavailableView {
            Label("Check your inbox", systemImage: "envelope.badge")
        } description: {
            Text("We sent a link to \(email). Tap it, then come back here.")
            if let message {
                Text(message)
            }
        } actions: {
            Button("I verified my email", action: checkAgain)
                .buttonStyle(.brand)
            Button("Send the email again", action: resend)
            Button("Sign out", action: signOut)
            Button("Delete account", role: .destructive) { isDeleting = true }
                .foregroundStyle(Color.danger)
        }
        .tint(Color.brand)
        .appBackground()
        .sheet(isPresented: $isDeleting) { DeleteAccountView() }
    }

    private func checkAgain() {
        Task {
            do {
                try await auth.refreshVerification()
                message = "Not verified yet. Open the link in the email first."
            } catch {
                message = error.localizedDescription
            }
        }
    }

    private func resend() {
        Task {
            do {
                try await auth.resendVerification()
                message = "Sent again."
            } catch {
                message = error.localizedDescription
            }
        }
    }

    private func signOut() {
        do {
            try auth.signOut()
        } catch {
            message = error.localizedDescription
        }
    }
}
