import Foundation

/// The parts of the Progress tab.
enum ProgressSection: String, CaseIterable, Identifiable {
    case analytics = "Analytics"
    case exercises = "Exercises"
    case history = "History"

    var id: Self { self }
}
