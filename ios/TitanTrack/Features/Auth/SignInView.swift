import SwiftUI

/// Sign in with Google or email: the same accounts as the website.
struct SignInView: View {
    @Environment(AuthService.self) private var auth
    @State private var email = ""
    @State private var password = ""
    @State private var isCreatingAccount = false
    @State private var isWorking = false
    @State private var message: String?

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    VStack(spacing: Theme.smallSpacing) {
                        Image(systemName: "dumbbell.fill")
                            .font(.largeTitle)
                            .foregroundStyle(.tint)
                            .accessibilityHidden(true)
                        Text("TitanTrack")
                            .font(.largeTitle.bold())
                        Text("Your workouts, synced with the website.")
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .listRowBackground(Color.clear)
                }

                Section {
                    Button("Continue with Google", systemImage: "person.crop.circle.badge.checkmark", action: signInWithGoogle)
                        .disabled(isWorking)
                }

                Section(isCreatingAccount ? "Create an account" : "Sign in with email") {
                    TextField("Email", text: $email)
                        .textContentType(.emailAddress)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    SecureField("Password", text: $password)
                        .textContentType(isCreatingAccount ? .newPassword : .password)
                    Button(isCreatingAccount ? "Create account" : "Sign in", action: submitEmail)
                        .disabled(isWorking || email.isEmpty || password.count < 6)
                    Button(isCreatingAccount ? "I already have an account" : "Create an account", action: toggleMode)
                    if isCreatingAccount == false {
                        Button("Forgot password?", action: resetPassword)
                            .disabled(email.isEmpty)
                    }
                }

                if let message {
                    Section {
                        Text(message)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
    }

    private func toggleMode() {
        isCreatingAccount.toggle()
        message = nil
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
                message = error.localizedDescription
            }
            isWorking = false
        }
    }
}

#Preview {
    SignInView()
        .environment(AuthService())
}
