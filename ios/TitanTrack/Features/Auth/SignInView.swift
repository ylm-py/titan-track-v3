import SwiftUI

/// Sign in with Apple, Google or email: the same accounts as the website.
struct SignInView: View {
    @Environment(AuthService.self) private var auth
    @State private var email = ""
    @State private var password = ""
    @State private var isCreatingAccount = false
    @State private var isWorking = false
    @State private var message: String?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                Wordmark()
                    .padding(.top, 24)
                PageHeader(eyebrow: "Strength Journal", title: "Log the lift.\nEarn the number.", subtitle: "Same account as the website: your routines, plan and history come with you.")

                VStack(spacing: 12) {
                    AppleSignInButton(onAccount: signIn, onError: show)
                    GoogleButton(title: "Continue with Google", action: signInWithGoogle)
                }
                .disabled(isWorking)

                VStack(alignment: .leading, spacing: 12) {
                    CardTitle(title: isCreatingAccount ? "Create an account" : "Sign in with email", systemImage: "envelope")
                    AuthTextField(title: "Email", text: $email, isSecure: false)
                        .textContentType(.emailAddress)
                        .keyboardType(.emailAddress)
                    AuthTextField(title: "Password", text: $password, isSecure: true)
                        .textContentType(isCreatingAccount ? .newPassword : .password)
                    Button(isCreatingAccount ? "Create account" : "Sign in", action: submitEmail)
                        .buttonStyle(.brandFullWidth)
                        .disabled(isWorking || email.isEmpty || password.count < 6)
                        .opacity(isWorking || email.isEmpty || password.count < 6 ? 0.5 : 1)
                    HStack {
                        Button(isCreatingAccount ? "I have an account" : "Create an account", action: toggleMode)
                        Spacer()
                        if isCreatingAccount == false {
                            Button("Forgot password?", action: resetPassword)
                                .disabled(email.isEmpty)
                        }
                    }
                    .font(AppFont.body(15, .semibold, relativeTo: .subheadline))
                    .foregroundStyle(Color.brand)
                    .frame(minHeight: 44)
                }
                .card()

                #if DEBUG && targetEnvironment(simulator)
                DemoSignInButton()
                #endif

                if let message {
                    Text(message)
                        .font(AppFont.body(14))
                        .foregroundStyle(Color.muted)
                }

                LegalLinks()
            }
            .padding(Theme.spacing)
        }
        .scrollDismissesKeyboard(.interactively)
        .appBackground()
    }

    private func toggleMode() {
        isCreatingAccount.toggle()
        message = nil
    }

    private func signIn(with apple: AppleAccount) {
        run { try await auth.signIn(with: apple) }
    }

    private func signInWithGoogle() {
        run { try await auth.signInWithGoogle() }
    }

    private func submitEmail() {
        let address = email.trimmingCharacters(in: .whitespaces)
        if isCreatingAccount {
            run { try await auth.createAccount(email: address, password: password) }
        } else {
            run { try await auth.signIn(email: address, password: password) }
        }
    }

    private func resetPassword() {
        run {
            try await auth.sendPasswordReset(email: email.trimmingCharacters(in: .whitespaces))
            message = "Password reset email sent."
        }
    }

    private func run(_ operation: @escaping () async throws -> Void) {
        isWorking = true
        message = nil
        Task {
            do {
                try await operation()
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

#Preview {
    SignInView()
        .environment(AuthService())
        .environment(ExerciseCatalog())
}
