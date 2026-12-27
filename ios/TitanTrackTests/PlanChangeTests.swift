import Foundation
import Testing
@testable import TitanTrack

struct PlanChangeTests {
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Paris") ?? .gmt
        return calendar
    }

    /// December 2026: the 6th is a Sunday.
    private func day(_ day: Int, hour: Int = 12) throws -> Date {
        try #require(calendar.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour)))
    }

    /// Upper A on Sunday, Lower A on Tuesday.
    private var program: Program {
        var program = Program.empty()
        program.days[0].templateId = "upper"
        program.days[2].templateId = "lower"
        return program
    }

    @Test func movingASessionLeavesTheWeeklyPlanAlone() throws {
        var program = program
        try program.move(from: day(8), to: day(9), now: day(7), calendar: calendar)

        #expect(try program.templateID(on: day(8), calendar: calendar) == nil)
        #expect(try program.templateID(on: day(9), calendar: calendar) == "lower")
        #expect(try program.templateID(on: day(15), calendar: calendar) == "lower")
        #expect(program.days == self.program.days)
    }

    @Test func movingOntoAnotherSessionTradesThem() throws {
        var program = program
        try program.move(from: day(6), to: day(8), now: day(6), calendar: calendar)

        #expect(try program.templateID(on: day(6), calendar: calendar) == "lower")
        #expect(try program.templateID(on: day(8), calendar: calendar) == "upper")
    }

    @Test func movingBackLeavesNoChange() throws {
        var program = program
        try program.move(from: day(8), to: day(9), now: day(7), calendar: calendar)
        try program.move(from: day(9), to: day(8), now: day(7), calendar: calendar)

        #expect(program.changes == nil)
    }

    @Test func oldChangesAreDropped() throws {
        var program = program
        try program.set(nil, on: day(6), now: day(6), calendar: calendar)
        try program.set(nil, on: day(20), now: day(20), calendar: calendar)

        #expect(program.changes?.map(\.date) == ["2026-12-20"])
    }

    @Test func deletingARoutineAlsoRemovesItsChanges() throws {
        var program = program
        try program.set("upper", on: day(10), now: day(6), calendar: calendar)
        program.removeTemplate("upper")

        #expect(program.changes == nil)
        #expect(program.days[0].templateId == nil)
        #expect(program.days[0].label == "Rest")
        #expect(program.days[2].templateId == "lower")
    }

    @Test func deloadLastsSevenDays() throws {
        var program = program
        program.deloadStart = "2026-12-28"
        let days = try [27, 28, 31].map { try program.isDeload(on: day($0, hour: 23), calendar: calendar) }
        let january = try [3, 4].map { number in
            program.isDeload(on: try #require(calendar.date(from: DateComponents(year: 2027, month: 1, day: number, hour: 1))), calendar: calendar)
        }

        #expect(days == [false, true, true])
        #expect(january == [true, false])
    }

    @Test func savedPlanKeepsTheChanges() throws {
        var program = program
        try program.set(nil, on: day(8), now: day(7), calendar: calendar)
        program.deloadStart = "2026-12-28"
        let decoded = try JSONDecoder().decode(Program.self, from: JSONEncoder().encode(program))

        #expect(decoded == program)
        #expect(decoded.changes == [PlanChange(date: "2026-12-08", templateId: nil)])
    }

    @Test func streakStopsAtADeloadOrALongBreak() throws {
        let now = try day(27)
        let sessions = (0..<20).map { index in
            Fixtures.session(on: now.addingTimeInterval(-Double(index) * 3.5 * 86_400), sets: [])
        }
        #expect(TrainingStreak.weeks(in: sessions, now: now, calendar: calendar) == 9)

        var withDeload = sessions
        withDeload[6].deload = true
        #expect(TrainingStreak.weeks(in: withDeload, now: now, calendar: calendar) == 2)

        #expect(TrainingStreak.weeks(in: Array(sessions[0...2]) + Array(sessions[8...]), now: now, calendar: calendar) == 1)
    }

    @Test func pastWorkoutStartsAtTheUsualTime() throws {
        let history = [Fixtures.session(on: try day(20, hour: 17), sets: [])]

        #expect(try PastWorkout.start(on: day(10), history: history, now: day(27), calendar: calendar) == day(10, hour: 17))
        #expect(try PastWorkout.start(on: day(27), history: history, now: day(27), calendar: calendar) == day(27))
        #expect(PastWorkout.duration(of: "Upper A", history: history) == 60)
    }
}
