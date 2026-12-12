import AppIntents

/// The pause and resume button on the Lock Screen and in the Dynamic Island.
nonisolated struct TogglePauseIntent: LiveActivityIntent {
    static let title: LocalizedStringResource = "Pause or Resume Workout"
    static let isDiscoverable = false

    init() {}

    func perform() async throws -> some IntentResult {
        await WorkoutActionBridge.perform(.togglePause)
        return .result()
    }
}
