import AppIntents

/// The "Skip rest" button on the Lock Screen and in the Dynamic Island.
nonisolated struct SkipRestIntent: LiveActivityIntent {
    static let title: LocalizedStringResource = "Skip Rest"
    static let isDiscoverable = false

    init() {}

    func perform() async throws -> some IntentResult {
        await WorkoutActionBridge.perform(.skipRest)
        return .result()
    }
}
