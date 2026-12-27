import Foundation
import Testing
@testable import TitanTrack

struct WorkoutHistoryTests {
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Paris") ?? .gmt
        return calendar
    }

    @Test func findsTodaysWorkoutByLocalDay() throws {
        let now = try #require(calendar.date(from: DateComponents(year: 2026, month: 12, day: 12, hour: 21)))
        let morning = try #require(calendar.date(from: DateComponents(year: 2026, month: 12, day: 12, hour: 0, minute: 30)))
        let yesterday = try #require(calendar.date(from: DateComponents(year: 2026, month: 12, day: 11, hour: 23)))
        let history = [Fixtures.session(on: yesterday, sets: []), Fixtures.session(on: morning, sets: [])]

        let today = WorkoutHistory.todaysWorkout(in: history, now: now, calendar: calendar)

        #expect(today?.id == history[1].id)
    }

    @Test func lastSetsSkipMissedAndEmptyWorkouts() {
        let older = Fixtures.session(on: .now.addingTimeInterval(-7 * 86_400), sets: [WorkoutSet(reps: 6, weight: 40, completed: true)])
        let newer = Fixtures.session(on: .now.addingTimeInterval(-86_400), sets: [WorkoutSet(reps: 0, weight: 40, completed: false, missed: true)])

        let last = WorkoutHistory.lastSets(for: "0025", in: [newer, older])

        #expect(last.map(\.reps) == [6])
    }

    @Test(arguments: zip([6, 7, 8, 12], [0, 1, 2, 6]))
    func weekdayMatchesJavaScript(day: Int, expected: Int) throws {
        // December 2026: the 6th is a Sunday.
        let date = try #require(calendar.date(from: DateComponents(year: 2026, month: 12, day: day, hour: 12)))
        #expect(WorkoutHistory.weekday(of: date, calendar: calendar) == expected)
    }

    @Test func findsTheNewestWorkoutOfARoutine() {
        let older = Fixtures.session(on: .now.addingTimeInterval(-7 * 86_400), sets: [])
        let newer = Fixtures.session(on: .now.addingTimeInterval(-86_400), sets: [])

        #expect(WorkoutHistory.last(named: "Upper A", in: [older, newer])?.id == newer.id)
        #expect(WorkoutHistory.last(named: "Lower A", in: [older, newer]) == nil)
    }
}
