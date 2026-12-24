import SwiftUI

extension Color {
    /// A body area at rest, slightly stronger than the hairlines so it shows on a card.
    static let muscleAtRest = Color.line.mix(with: .muted, by: 0.12)

    /// A trained area: the resting gray turning into the brand color.
    static func muscle(level: Double) -> Color {
        muscleAtRest.mix(with: .brand, by: level)
    }
}
