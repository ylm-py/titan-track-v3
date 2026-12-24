import Foundation

/// The numbers in a target such as "5–7", "10" or "10 each leg".
nonisolated struct RepRange: Equatable, Sendable {
    let lower: Int
    let upper: Int

    /// Nil when there is no rep count: "max", "30 s".
    init?(_ text: String?) {
        guard let text,
              let match = text.firstMatch(of: /(\d+)(?:\s*[-–—]\s*(\d+))?\s*(s\b|sec|min)?/.ignoresCase()),
              match.output.3 == nil,
              let first = Int(match.output.1) else { return nil }
        let last = match.output.2.flatMap { Int($0) } ?? first
        guard first > 0, last >= first else { return nil }
        lower = first
        upper = last
    }
}
