import UserNotifications

enum UNUserNotificationCenterBridge {
    static func setDelegate(_ delegate: any UNUserNotificationCenterDelegate) {
        UNUserNotificationCenter.current().delegate = delegate
    }
}
