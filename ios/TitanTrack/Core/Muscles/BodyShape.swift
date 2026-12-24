import SwiftUI

/// One area of the body drawing.
nonisolated struct BodyShape: Sendable {
    /// Nil for parts that never light up: head, hands, knees, feet.
    let muscle: Muscle?
    let path: Path
}
