import Foundation
import Testing
@testable import TitanTrack

struct WeightTrendTests {
    private let now = Date(timeIntervalSince1970: 1_798_300_000)

    private func points(_ entries: [(daysAgo: Double, weight: Double)]) -> [WeightPoint] {
        entries.enumerated().map { WeightPoint(id: "\($0.offset)", date: now.addingTimeInterval(-$0.element.daysAgo * 86_400), weight: $0.element.weight) }
    }

    @Test func steadyGainGivesTheWeeklyRate() throws {
        let trend = try #require(WeightTrend(points: points([(21, 70), (14, 70.4), (7, 70.8), (0, 71.2)]), now: now))

        #expect(trend.kilogramsPerWeek == 0.4)
        #expect(trend.status(for: .gain) == .onTrack)
        #expect(trend.status(for: .hold) == .driftingUp)
        let date = try #require(trend.goalDate(for: 73.2))
        #expect(abs(date.timeIntervalSince(now) - 35 * 86_400) < 86_400)
        #expect(trend.goalDate(for: 69) == nil)
    }

    @Test func weighInsOlderThanFourWeeksDoNotCount() throws {
        let trend = try #require(WeightTrend(points: points([(60, 60), (14, 70), (7, 70), (0, 70)]), now: now))

        #expect(trend.kilogramsPerWeek == 0)
        #expect(trend.goalDate(for: 75) == nil)
    }

    @Test func needsThreeWeighInsOverAWeek() {
        #expect(WeightTrend(points: points([(10, 70), (0, 71)]), now: now) == nil)
        #expect(WeightTrend(points: points([(3, 70), (2, 70), (0, 71)]), now: now) == nil)
    }

    @Test(arguments: [(0.1, WeightTrend.Status.tooSlow), (0.25, .onTrack), (0.7, .tooFast), (-0.3, .tooSlow)])
    func gaining(rate: Double, expected: WeightTrend.Status) throws {
        let trend = try #require(WeightTrend(points: points([(14, 70), (7, 70 + rate), (0, 70 + rate * 2)]), now: now))
        #expect(trend.status(for: .gain) == expected)
    }

    @Test(arguments: [(-0.1, WeightTrend.Status.tooSlow), (-0.5, .onTrack), (-1.2, .tooFast), (0.3, .tooSlow)])
    func losing(rate: Double, expected: WeightTrend.Status) throws {
        let trend = try #require(WeightTrend(points: points([(14, 80), (7, 80 + rate), (0, 80 + rate * 2)]), now: now))
        #expect(trend.status(for: .lose) == expected)
    }

    @Test func directionRoundTrips() {
        for direction in WeightDirection.allCases {
            let pace = direction.pace(from: 0.25, to: 0.5000000001)
            #expect(WeightDirection(pace: pace) == direction)
        }
        #expect(WeightDirection.lose.pace(from: 0.25, to: 0.5) == WeightPace(min: -0.5, max: -0.25))
    }
}
