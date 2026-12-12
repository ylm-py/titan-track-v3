import Foundation
import UserNotifications

/// Local notifications: the end of a rest, and workout reminders from the weekly plan.
/// Local notifications fire on time even when the app is closed, which the web app
/// could not do reliably.
enum NotificationScheduler {
    private static let restID = "rest-end"
    private static let reminderPrefix = "reminder-"

    @discardableResult
    static func requestAuthorization() async -> Bool {
        (try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])) ?? false
    }

    static func scheduleRestEnd(at date: Date, nextUp: String) async {
        let interval = date.timeIntervalSinceNow
        guard interval > 0.5 else { return }
        let content = UNMutableNotificationContent()
        content.title = "Rest over"
        content.body = "Next: \(nextUp)"
        content.sound = .default
        content.interruptionLevel = .timeSensitive
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: interval, repeats: false)
        let request = UNNotificationRequest(identifier: restID, content: content, trigger: trigger)
        try? await UNUserNotificationCenter.current().add(request)
    }

    static func cancelRestEnd() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [restID])
        UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: [restID])
    }

    /// One repeating reminder per training day of the plan, at the chosen time.
    static func scheduleReminders(for state: AppState, settings: ReminderSettings) async {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: (0..<7).map { "\(reminderPrefix)\($0)" })
        guard settings.isEnabled, let program = state.program else { return }

        for day in program.days {
            guard let template = state.template(withID: day.templateId) else { continue }
            let content = UNMutableNotificationContent()
            content.title = "Workout today"
            content.body = "\(template.name) · \(template.exercises.count) exercises"
            content.sound = .default

            var components = DateComponents()
            components.weekday = day.weekday + 1
            components.hour = settings.hour
            components.minute = settings.minute
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
            let request = UNNotificationRequest(identifier: "\(reminderPrefix)\(day.weekday)", content: content, trigger: trigger)
            try? await center.add(request)
        }
    }
}
