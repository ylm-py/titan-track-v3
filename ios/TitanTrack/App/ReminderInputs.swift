import Foundation

/// What the reminders were last scheduled from, to skip needless rescheduling.
struct ReminderInputs: Equatable {
    var program: Program?
    var templates: [String]
    var settings: ReminderSettings
    /// Reminders are planned for the coming weeks, so each new day adds one.
    var day: String
}
