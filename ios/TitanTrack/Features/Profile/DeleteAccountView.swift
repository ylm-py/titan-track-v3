import SwiftUI

/// Explains what goes away, asks the user to sign in once more, then deletes everything.
struct DeleteAccountView: View {
    @Environment(AuthService.self) private var auth
    @Environment(StateStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var password = ""
    @State private var isWorking = false
    @State private var message: String?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text("This deletes your account and everything in it: workouts, routines, plan, weigh-ins and body stats. It disappears from this phone and from the website.")
                    Text("It happens right away and cannot be undone.")
                        .fontWeight(.semibold)
                    confirmation
                        .disabled(isWorking)
                    if isWorking {
                        ProgressView("Deleting…")
                            .frame(maxWidth: .infinity)
                    }
                    if let message {
                        Text(message)
                            .foregroundStyle(Color.danger)
                    }
                }
                .font(AppFont.body(16))
                .foregroundStyle(Color.ink)
                .padding(Theme.spacing)
            }
            .scrollDismissesKeyboard(.interactively)
            .appBackground()
            .navigationTitle("Delete account")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .disabled(isWorking)
                }
            }
        }
        .interactiveDismissDisabled(isWorking)
    }

    @ViewBuilder private var confirmation: some View {
        switch auth.signInMethod {
        case .apple:
            Text("Sign in with Apple once more to delete it.")
                .foregroundStyle(Color.muted)
            AppleSignInButton(onAccount: deleteAppleAccount, onError: show)
        case .google:
            Text("Sign in with Google once more to delete it.")
                .foregroundStyle(Color.muted)
            GoogleButton(title: "Continue and delete", action: deleteGoogleAccount)
        case .password:
            Text("Type your password to delete it.")
                .foregroundStyle(Color.muted)
            AuthTextField(title: "Password", text: $password, isSecure: true)
                .textContentType(.password)
            Button("Delete my account", role: .destructive, action: deletePasswordAccount)
                .buttonStyle(BrandButtonStyle(fill: .danger, fullWidth: true))
                .disabled(password.isEmpty)
                .opacity(password.isEmpty ? 0.5 : 1)
        case nil:
            Text("Sign in with a real account to delete it.")
                .foregroundStyle(Color.muted)
        }
    }

    private func deleteAppleAccount(_ apple: AppleAccount) {
        delete(appleCode: apple.authorizationCode) { try await auth.confirmIdentity(with: apple) }
    }

    private func deleteGoogleAccount() {
        delete { try await auth.confirmIdentityWithGoogle() }
    }

    private func deletePasswordAccount() {
        delete { try await auth.confirmIdentity(password: password) }
    }

    private func delete(appleCode: String? = nil, confirm: @escaping () async throws -> Void) {
        isWorking = true
        message = nil
        Task {
            do {
                try await confirm()
                // Does nothing before the email is verified: there is no data yet.
                try await store.deleteAllData()
                try await auth.deleteAccount(appleCode: appleCode)
                dismiss()
            } catch {
                show(error)
            }
            isWorking = false
        }
    }

    private func show(_ error: any Error) {
        message = AuthError.message(for: error)
    }
}
