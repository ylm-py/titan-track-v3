import Foundation

/// The weekly plan. Matches `Program` in the web app.
nonisolated struct Program: Codable, Equatable, Identifiable, Sendable {
    var id: String
    var name: String
    /// Exactly 7 days, indexed by weekday 0…6.
    var days: [ProgramDay]
    var createdAt: String
    /// Days that differ from the weekly plan. Nil when there are none.
    var changes: [PlanChange]?
    /// The first day of a deload week, as a `DayKey`.
    var deloadStart: String?

    init(id: String = RecordID.make("prog"), name: String, days: [ProgramDay], createdAt: String = ISODate.string(from: .now)) {
        self.id = id
        self.name = name
        self.days = days
        self.createdAt = createdAt
    }

    static func empty(named name: String = "My plan") -> Program {
        Program(name: name, days: (0..<7).map { ProgramDay(weekday: $0, templateId: nil, label: "") })
    }

    func day(for weekday: Int) -> ProgramDay? {
        days.first { $0.weekday == weekday }
    }
}
