import SwiftUI

/// The website's three typefaces. Each one scales with Dynamic Type.
/// - Barlow Condensed for titles, set in capitals like the site.
/// - Barlow for body text.
/// - Spline Sans Mono for numbers: weights, reps, timers.
nonisolated enum AppFont {
    enum Weight: Sendable {
        case regular, medium, semibold, bold, extraBold
    }

    static func display(_ size: Double, _ weight: Weight = .bold, relativeTo style: Font.TextStyle = .title2) -> Font {
        let name = switch weight {
        case .regular, .medium: "BarlowCondensed-Medium"
        case .semibold: "BarlowCondensed-SemiBold"
        case .bold: "BarlowCondensed-Bold"
        case .extraBold: "BarlowCondensed-ExtraBold"
        }
        return .custom(name, size: size, relativeTo: style)
    }

    static func body(_ size: Double = 17, _ weight: Weight = .regular, relativeTo style: Font.TextStyle = .body) -> Font {
        let name = switch weight {
        case .regular: "Barlow-Regular"
        case .medium: "Barlow-Medium"
        case .semibold: "Barlow-SemiBold"
        case .bold, .extraBold: "Barlow-Bold"
        }
        return .custom(name, size: size, relativeTo: style)
    }

    static func mono(_ size: Double, _ weight: Weight = .semibold, relativeTo style: Font.TextStyle = .body) -> Font {
        let font = Font.custom("Spline Sans Mono", size: size, relativeTo: style)
        return switch weight {
        case .regular, .medium: font.weight(.medium)
        case .semibold: font.weight(.semibold)
        case .bold, .extraBold: font.weight(.bold)
        }
    }
}
