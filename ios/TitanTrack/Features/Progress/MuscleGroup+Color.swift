import SwiftUI

extension MuscleGroup {
    var color: Color {
        switch self {
        case .chest: .chartChest
        case .back: .chartBack
        case .legs: .chartLegs
        case .shoulders: .chartShoulders
        case .core: .chartCore
        case .arms: .chartArms
        case .other: .faint
        }
    }
}
