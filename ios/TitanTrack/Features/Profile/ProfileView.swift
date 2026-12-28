import SwiftUI

/// The profile, laid out like the website: user card, body stats, weigh-ins, training
/// settings and the account.
struct ProfileView: View {
    @Environment(AuthService.self) private var auth
    @Environment(StateStore.self) private var store
    @Environment(\.appServices) private var services
    @State private var draft = UserProfile(name: "", age: 0, height: 0, weight: 0, goalWeight: 0)
    @State private var isEditing = false
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            TopBarScreen {
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        ProfileHeader(isEditing: isEditing, onEdit: startEditing, onSave: save, onSignOut: signOut)
                        if let errorMessage {
                            Text(errorMessage)
                                .font(AppFont.body(14))
                                .foregroundStyle(Color.danger)
                        }
                        UserCard(name: $draft.name, isEditing: isEditing, email: email)
                        BodyStatsGrid(profile: $draft, isEditing: isEditing)
                        BodyweightLogCard()
                        TrainingSettingsCard(onRemindersChanged: remindersChanged, onTimeChanged: timeChanged)
                        ExerciseListCard()
                        AboutCard()
                    }
                    .padding(Theme.spacing)
                }
                .scrollDismissesKeyboard(.interactively)
            }
            .navigationDestination(for: ProfileRoute.self) { route in
                switch route {
                case .weighIns: WeighInsView()
                case .licenses: LicensesView()
                }
            }
            .onChange(of: store.state.profile, initial: true) { old, profile in
                guard let profile else { return }
                if isEditing == false {
                    draft = profile
                } else {
                    // Changed below while editing: saving must not bring the old values back.
                    if old?.weight != profile.weight { draft.weight = profile.weight }
                    if old?.goalWeight != profile.goalWeight { draft.goalWeight = profile.goalWeight }
                    draft.weightPace = profile.weightPace
                }
            }
        }
    }

    private var email: String? {
        if case .signedIn(_, let email) = auth.state { email } else { nil }
    }

    private func startEditing() {
        isEditing = true
    }

    /// A changed weight is also logged as today's weigh-in.
    private func save() {
        let profile = draft
        store.update { state in
            let hasNewWeight = state.profile?.weight != profile.weight
            state.profile = profile
            if hasNewWeight {
                state.logBodyweight(profile.weight, on: .now)
            }
        }
        isEditing = false
    }

    private func remindersChanged(_ isOn: Bool) async -> Bool {
        if isOn, await NotificationScheduler.requestAuthorization() == false {
            errorMessage = "Notifications are off for TitanTrack. Turn them on in Settings."
            return false
        }
        errorMessage = nil
        services?.rescheduleReminders(force: true)
        return true
    }

    private func timeChanged() {
        services?.rescheduleReminders(force: true)
    }

    private func signOut() {
        do {
            try auth.signOut()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
