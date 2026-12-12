import SwiftUI

/// Body stats, reminders, rest timer default and the account.
struct ProfileView: View {
    @Environment(AuthService.self) private var auth
    @Environment(StateStore.self) private var store
    @Environment(ExerciseCatalog.self) private var catalog
    @Environment(\.appServices) private var services
    @AppStorage(ReminderSettings.enabledKey) private var remindersOn = false
    @AppStorage(ReminderSettings.timeKey) private var reminderTime = "17:00"
    @AppStorage(WorkoutController.defaultRestKey) private var defaultRest = 90
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            Form {
                ProfileStatsSection()

                Section {
                    Toggle("Workout reminders", isOn: $remindersOn)
                    if remindersOn {
                        DatePicker("Time", selection: reminderDate, displayedComponents: .hourAndMinute)
                    }
                    Picker("Default rest", selection: $defaultRest) {
                        ForEach(Theme.restOptions, id: \.self) { seconds in
                            Text(TargetFormatter.rest(seconds)).tag(seconds)
                        }
                    }
                } header: {
                    Text("Training")
                } footer: {
                    Text("Reminders fire on the training days of your plan. The default rest is used when a routine has no rest target.")
                }

                Section("Exercise list") {
                    LabeledContent("Exercises", value: catalog.exercises.count, format: .number)
                    Button("Download again", systemImage: "arrow.clockwise") {
                        Task { await catalog.refresh() }
                    }
                    .disabled(catalog.isLoading)
                }

                Section("Account") {
                    if case .signedIn(_, let email) = auth.state, let email {
                        LabeledContent("Signed in as", value: email)
                    }
                    Button("Sign out", role: .destructive, action: signOut)
                }

                if let errorMessage {
                    Text(errorMessage)
                        .foregroundStyle(.red)
                }
            }
            .navigationTitle("Profile")
            .task { await catalog.loadIfNeeded() }
            .onChange(of: remindersOn) { _, isOn in
                remindersChanged(isOn: isOn)
            }
            .onChange(of: reminderTime) {
                services?.rescheduleReminders(force: true)
            }
        }
    }

    /// The stored "HH:mm" text shown as a time picker.
    private var reminderDate: Binding<Date> {
        Binding {
            let parts = reminderTime.split(separator: ":").compactMap { Int($0) }
            let components = DateComponents(hour: parts.first ?? 17, minute: parts.last ?? 0)
            return Calendar.current.date(from: components) ?? .now
        } set: { date in
            let components = Calendar.current.dateComponents([.hour, .minute], from: date)
            reminderTime = "\((components.hour ?? 17).formatted(.number.precision(.integerLength(2)))):\((components.minute ?? 0).formatted(.number.precision(.integerLength(2))))"
        }
    }

    private func remindersChanged(isOn: Bool) {
        Task {
            if isOn, await NotificationScheduler.requestAuthorization() == false {
                errorMessage = "Notifications are off for TitanTrack. Turn them on in Settings."
                remindersOn = false
                return
            }
            services?.rescheduleReminders(force: true)
        }
    }

    private func signOut() {
        do {
            try auth.signOut()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
