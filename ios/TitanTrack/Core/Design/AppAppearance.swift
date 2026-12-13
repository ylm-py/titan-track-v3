import SwiftUI

/// Light, dark, or follow the phone.
enum AppAppearance: String {
    static let storageKey = "appearance"

    case system
    case light
    case dark

    var colorScheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }
}
