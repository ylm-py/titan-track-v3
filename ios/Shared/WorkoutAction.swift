import Foundation

/// Actions the Lock Screen and Dynamic Island buttons can ask the app to do.
nonisolated enum WorkoutAction: String, Sendable {
    case skipRest
    case togglePause
    case addRestTime
}
