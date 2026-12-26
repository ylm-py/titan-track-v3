import Foundation
import Testing
@testable import TitanTrack

struct BodyweightLogTests {
    private let calendar = Calendar.current
    private let now = Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 27, hour: 9)) ?? .now

    private func daysAgo(_ days: Int) -> Date {
        calendar.date(byAdding: .day, value: -days, to: now) ?? now
    }

    private func state(_ entries: [(id: String, daysAgo: Int, weight: Double)]) -> AppState {
        AppState(
            profile: UserProfile(name: "Test", age: 30, height: 178, weight: entries.last?.weight ?? 70, goalWeight: 75),
            bodyweightLog: entries.map { BodyweightEntry(id: $0.id, date: ISODate.string(from: daysAgo($0.daysAgo)), weight: $0.weight) }
        )
    }

    @Test func todayBecomesTheProfileWeightWithTwoDecimals() {
        var state = state([("a", 3, 70)])
        state.logBodyweight(70.354, on: now, now: now)

        #expect(state.bodyweightLog.map(\.weight) == [70, 70.35])
        #expect(state.bodyweightLog.last?.date == ISODate.string(from: now))
        #expect(state.profile?.weight == 70.35)
    }

    @Test func missedDayGoesInOrderAndKeepsTheProfileWeight() throws {
        var state = state([("a", 5, 69.5), ("b", 1, 70.2)])
        state.logBodyweight(69.85, on: daysAgo(3), now: now)

        #expect(state.bodyweightLog.map(\.weight) == [69.5, 69.85, 70.2])
        #expect(state.profile?.weight == 70.2)
        let date = try #require(ISODate.date(from: state.bodyweightLog[1].date))
        #expect(calendar.isDate(date, inSameDayAs: daysAgo(3)))
    }

    @Test func sameDayIsReplaced() {
        var state = state([("a", 5, 69.5), ("b", 1, 70.2)])
        state.logBodyweight(69.95, on: daysAgo(5), now: now)

        #expect(state.bodyweightLog.map(\.weight) == [69.95, 70.2])
    }

    @Test func editingKeepsTheTimeOnTheSameDayAndCanMoveToAnother() {
        var state = state([("a", 5, 69.5), ("b", 1, 70.2)])
        let time = state.bodyweightLog[1].date
        state.logBodyweight(70.4, on: daysAgo(1), editing: "b", now: now)
        #expect(state.bodyweightLog[1] == BodyweightEntry(id: "b", date: time, weight: 70.4))
        #expect(state.profile?.weight == 70.4)

        state.logBodyweight(70.4, on: daysAgo(8), editing: "b", now: now)
        #expect(state.bodyweightLog.map(\.id) == ["b", "a"])
        #expect(state.profile?.weight == 69.5)
    }

    @Test func deletingTheLatestGoesBackToTheOneBefore() {
        var state = state([("a", 5, 69.5), ("b", 1, 70.2)])
        state.deleteBodyweight("b")

        #expect(state.bodyweightLog.map(\.id) == ["a"])
        #expect(state.profile?.weight == 69.5)
    }

    @Test func rowsShowTheChangeSinceTheWeighInBefore() {
        let points = WorkoutAnalytics.weightPoints(in: state([("a", 5, 69.5), ("b", 1, 70.25)]).bodyweightLog)

        #expect(points.map(\.change) == [nil, 0.75])
    }

    @Test(arguments: [("72,35", "72,35"), ("72.359", "72.35"), ("7,2,5", "7,25"), ("72 kg", "72"), ("", "")])
    func typingStopsAtTwoDecimals(typed: String, expected: String) {
        #expect(BodyweightInput.cleaned(typed) == expected)
    }

    @Test(arguments: [("72,35", 72.35), ("72.3", 72.3), ("72,", 72), ("7235", nil), ("7", nil), ("", nil)] as [(String, Double?)])
    func readsCommaAndPoint(text: String, expected: Double?) {
        #expect(BodyweightInput.kilograms(from: text) == expected)
    }

    @Test func weighInsAlwaysShowTwoDecimals() {
        #expect(WeightFormat.bodyweight(70.2) == "\(70.2.formatted(.number.precision(.fractionLength(2)))) kg")
        #expect(BodyweightInput.kilograms(from: WeightFormat.bodyweightNumber(70.2)) == 70.2)
    }
}
