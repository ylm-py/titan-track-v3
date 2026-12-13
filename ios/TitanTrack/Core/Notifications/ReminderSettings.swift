import Foundation

/// Reminder choices, kept on this device only (like on the web).
nonisolated struct ReminderSettings: Equatable, Sendable {
    static let enabledKey = "reminderEnabled"
    static let timeKey = "reminderTime"

    var isEnabled: Bool
    /// "HH:mm".
    var time: String

    var hour: Int { Int(time.prefix(2)) ?? 17 }
    var minute: Int { Int(time.suffix(2)) ?? 0 }

    static func load(from defaults: UserDefaults = .standard) -> ReminderSettings {
        ReminderSettings(
            isEnabled: defaults.bool(forKey: enabledKey),
            time: defaults.string(forKey: timeKey) ?? "17:00"
        )
    }
}
