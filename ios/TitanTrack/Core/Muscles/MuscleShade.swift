import Foundation

/// The five shades of the heat map, from untrained to most trained.
nonisolated enum MuscleShade: Int, CaseIterable, Identifiable, Sendable {
    case none, light, medium, strong, full

    var id: Self { self }

    /// For a weekly number of sets. The steps match `weeklyLabel`.
    init(weeklySets sets: Double) {
        self = switch sets {
        case ...0: .none
        case ..<5: .light
        case ..<10: .medium
        case ..<15: .strong
        default: .full
        }
    }

    /// For a share (0 to 1) of the most trained muscle.
    init(share: Double) {
        self = switch share {
        case ...0: .none
        case ..<0.25: .light
        case ..<0.5: .medium
        case ..<0.75: .strong
        default: .full
        }
    }

    /// How much of the brand color goes into the shade.
    var level: Double {
        switch self {
        case .none: 0
        case .light: 0.3
        case .medium: 0.55
        case .strong: 0.75
        case .full: 1
        }
    }

    var weeklyLabel: String {
        switch self {
        case .none: "0"
        case .light: "<5"
        case .medium: "5+"
        case .strong: "10+"
        case .full: "15+"
        }
    }
}
