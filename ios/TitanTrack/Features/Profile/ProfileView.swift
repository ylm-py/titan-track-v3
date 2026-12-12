import SwiftUI

/// The profile, laid out like the website: user card, body stats, training settings
/// and the account.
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
                        TrainingSettingsCard(onRemindersChanged: remindersChanged, onTimeChanged: timeChanged)
                        ExerciseListCard()
                    }
                    .padding(Theme.spacing)
                }
                .scrollDismissesKeyboard(.interactively)
            }
            .onChange(of: store.state.profile, initial: true) { _, profile in
                if isEditing == false, let profile {
                    draft = profile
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

    /// Also logs the weight in the bodyweight history when it changed, like the web.
    private func save() {
        let profile = draft
        store.update { state in
            if state.profile?.weight != profile.weight, profile.weight > 0 {
                state.bodyweightLog.append(BodyweightEntry(id: RecordID.make("bw"), date: ISODate.string(from: .now), weight: profile.weight))
            }
            state.profile = profile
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
