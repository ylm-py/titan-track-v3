#if DEBUG && targetEnvironment(simulator)
import Foundation

/// One exercise of the demo account, with the weight it starts at and how fast it goes up.
nonisolated struct DemoExercise: Sendable {
    let id: String
    let name: String
    let muscleGroup: String
    let target: String
    let secondary: [String]
    let equipment: String
    let startWeight: Double
    let weeklyStep: Double
    let reps: Int
    /// How many reps fewer the last set has. 0 makes the app suggest more weight.
    var drop = 1
    var hasWarmup = false
}
#endif
