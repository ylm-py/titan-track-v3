import Foundation

/// The choice in the weight goal sheet.
nonisolated enum WeightDirection: CaseIterable, Sendable {
    case lose, hold, gain, none

    init(pace: WeightPace?) {
        switch pace {
        case nil: self = .none
        case .some(let pace) where pace.isHolding: self = .hold
        case .some(let pace): self = pace.max > 0 ? .gain : .lose
        }
    }

    var title: String {
        switch self {
        case .lose: "Lose"
        case .hold: "Hold"
        case .gain: "Gain"
        case .none: "Off"
        }
    }

    var explanation: String {
        switch self {
        case .lose, .gain: "The chart shades this range, and tells you when your weekly rate is outside it."
        case .hold: "Tells you when your weight moves more than 0.1 kg per week."
        case .none: "No target pace. The chart still shows your weekly rate."
        }
    }

    var usualPace: WeightPace? {
        switch self {
        case .lose: .lose
        case .hold: .hold
        case .gain: .gain
        case .none: nil
        }
    }

    /// The range from the positive numbers in the sheet, rounded because steps of 0.05 are
    /// not exact in binary.
    func pace(from slowest: Double, to fastest: Double) -> WeightPace? {
        let slow = (slowest * 100).rounded() / 100
        let fast = (fastest * 100).rounded() / 100
        return switch self {
        case .lose: WeightPace(min: -fast, max: -slow)
        case .hold: .hold
        case .gain: WeightPace(min: slow, max: fast)
        case .none: nil
        }
    }
}
