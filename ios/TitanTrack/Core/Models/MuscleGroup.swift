import Foundation

/// The muscle groups used in charts. The order is fixed: neighbouring colors were
/// checked to stay apart for color-blind readers.
nonisolated enum MuscleGroup: String, CaseIterable, Sendable {
    case chest = "Chest"
    case back = "Back"
    case legs = "Legs"
    case shoulders = "Shoulders"
    case core = "Core"
    case arms = "Arms"
    /// Cardio, neck and full-body work.
    case other = "Other"

    init(name: String?) {
        self = name.flatMap(MuscleGroup.init(rawValue:)) ?? .other
    }
}
