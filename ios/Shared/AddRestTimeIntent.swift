import AppIntents

/// Adds 15 seconds to the rest timer from the Lock Screen.
nonisolated struct AddRestTimeIntent: LiveActivityIntent {
    static let title: LocalizedStringResource = "Add 15 Seconds of Rest"
    static let isDiscoverable = false

    init() {}

    func perform() async throws -> some IntentResult {
        await WorkoutActionBridge.perform(.addRestTime)
        return .result()
    }
}
