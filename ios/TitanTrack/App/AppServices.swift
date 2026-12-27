import FirebaseCore
import Foundation

/// Creates the app's services once and wires them together.
@MainActor
final class AppServices {
    let auth = AuthService()
    let store = StateStore()
    let catalog = ExerciseCatalog()
    let navigator = Navigator()
    let workout: WorkoutController
    private let notificationDelegate = NotificationDelegate()
    private var lastReminderInputs: ReminderInputs?
    private var reminderTask: Task<Void, Never>?

    /// Returns nil when GoogleService-Info.plist is missing (it is not in git).
    static func make() -> AppServices? {
        guard Bundle.main.url(forResource: "GoogleService-Info", withExtension: "plist") != nil else { return nil }
        FirebaseApp.configure()
        return AppServices()
    }

    private init() {
        workout = WorkoutController(store: store)
        UNUserNotificationCenterBridge.setDelegate(notificationDelegate)

        let workout = workout
        WorkoutActionBridge.handler = { action in workout.handle(action) }

        store.onChange = { [weak self] state in
            self?.stateDidChange(state)
        }
    }

    /// Reminders depend on the plan, the routine names and the settings.
    func rescheduleReminders(force: Bool = false) {
        let state = store.state
        let inputs = ReminderInputs(program: state.program, templates: state.templates.map { "\($0.id)|\($0.name)|\($0.exercises.count)" }, settings: .load(), day: DayKey.make(.now))
        guard force || inputs != lastReminderInputs else { return }
        lastReminderInputs = inputs
        // One after the other, so an older plan can never overwrite a newer one.
        reminderTask = Task { [previous = reminderTask] in
            await previous?.value
            await NotificationScheduler.scheduleReminders(for: state, settings: inputs.settings)
        }
    }

    private func stateDidChange(_ state: AppState) {
        WidgetPublisher.publish(state)
        rescheduleReminders()
        if state.activeWorkout?.id != workout.clock?.workoutID {
            workout.restore()
        }
    }
}
