import SwiftUI

/// Shared spacing and shapes, taken from the website's Tailwind classes.
enum Theme {
    static let spacing = 16.0
    static let smallSpacing = 8.0
    static let sectionSpacing = 32.0
    /// rounded-2xl
    static let cornerRadius = 16.0
    /// rounded-xl
    static let mediumCornerRadius = 12.0
    /// rounded-lg / rounded-md
    static let smallCornerRadius = 8.0
    static let photoHeight = 140.0
    /// The website's background grid.
    static let gridSize = 44.0
    static let restOptions = [45, 60, 75, 90, 120, 150, 180, 240]
}
