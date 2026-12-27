import Foundation
import UserNotifications

/// Local notifications: the end of a rest, and workout reminders from the weekly plan.
/// Local notifications fire on time even when the app is closed, which the web app
/// could not do reliably.
enum NotificationScheduler {
    private static let restID = "rest-end"
    private static let reminderPrefix = "reminder-"
    /// iOS keeps at most 64 planned notifications per app.
    private static let reminderDays = 28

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

    /// One reminder per training day for the next four weeks, at the chosen time. They have
    /// dates instead of repeating every week, so a moved or skipped session is right. The
    /// app plans them again each day it is opened.
    static func scheduleReminders(for state: AppState, settings: ReminderSettings, now: Date = .now) async {
        let center = UNUserNotificationCenter.current()
        let old = await center.pendingNotificationRequests().map(\.identifier).filter { $0.hasPrefix(reminderPrefix) }
        center.removePendingNotificationRequests(withIdentifiers: old)
        guard settings.isEnabled, state.program != nil else { return }

        let calendar = Calendar.current
        for offset in 0..<reminderDays {
            guard let day = calendar.date(byAdding: .day, value: offset, to: now),
                  let time = calendar.date(bySettingHour: settings.hour, minute: settings.minute, second: 0, of: day), time > now,
                  let template = state.plannedTemplate(on: day) else { continue }
            let content = UNMutableNotificationContent()
            content.title = "Workout today"
            content.body = "\(template.name) · \(template.exercises.count) exercises\(state.isDeload(on: day) ? " · deload week" : "")"
            content.sound = .default

            let components = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: time)
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
            let request = UNNotificationRequest(identifier: "\(reminderPrefix)\(DayKey.make(day))", content: content, trigger: trigger)
            try? await center.add(request)
        }
    }
}
