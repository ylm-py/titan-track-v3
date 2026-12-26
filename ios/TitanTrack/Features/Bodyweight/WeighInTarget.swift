import Foundation

/// What the weigh-in sheet is open for.
enum WeighInTarget: Identifiable {
    case new
    case existing(WeightPoint)

    var id: String {
        switch self {
        case .new: "new"
        case .existing(let point): point.id
        }
    }

    var point: WeightPoint? {
        switch self {
        case .new: nil
        case .existing(let point): point
        }
    }
}
