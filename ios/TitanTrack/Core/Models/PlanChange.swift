import Foundation

/// One day that differs from the weekly plan: a session moved, skipped or added.
nonisolated struct PlanChange: Codable, Equatable, Sendable {
    /// A `DayKey`.
    var date: String
    /// The routine for that day instead of the plan's. Nil is a rest day.
    var templateId: String?
}
