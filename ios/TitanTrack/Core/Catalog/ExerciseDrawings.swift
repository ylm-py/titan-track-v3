import UIKit

/// Our own drawings of an exercise: start and end position with the trained muscles colored.
/// They live in `Assets.xcassets/Drawings`, one image per catalog ID. Exercises without one
/// show the body map instead.
nonisolated enum ExerciseDrawings {
    static func assetName(for exerciseID: String) -> String? {
        let name = "Drawings/\(exerciseID)"
        return UIImage(named: name) == nil ? nil : name
    }
}
