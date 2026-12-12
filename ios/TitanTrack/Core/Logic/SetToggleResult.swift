import Foundation

/// What ticking a set did.
nonisolated enum SetToggleResult: Equatable, Sendable {
    case completed
    case missed
    case cleared
    case unchanged
}
