import Foundation

/// Connects Live Activity buttons to the running app.
///
/// The intents are compiled into the widget extension too, but the system runs
/// `LiveActivityIntent.perform()` in the app process. The app sets `handler` at
/// launch; in the extension it stays nil and the call does nothing.
@MainActor
enum WorkoutActionBridge {
    static var handler: ((WorkoutAction) async -> Void)?

    static func perform(_ action: WorkoutAction) async {
        await handler?(action)
    }
}
