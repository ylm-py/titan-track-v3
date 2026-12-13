import Foundation
import Testing
@testable import TitanTrack

struct WorkoutClockTests {
    private let start = Date(timeIntervalSince1970: 1_000_000)

    @Test func pausingFreezesTheRestAndResumingContinuesIt() {
        var clock = WorkoutClock(workoutID: "w")
        clock.startRest(seconds: 90, at: start)

        clock.togglePause(at: start.addingTimeInterval(30))
        #expect(clock.isPaused)
        #expect(clock.restRemaining(at: start.addingTimeInterval(500)) == 60)

        clock.togglePause(at: start.addingTimeInterval(100))
        #expect(clock.isPaused == false)
        #expect(clock.restEndsAt == start.addingTimeInterval(160))
        #expect(clock.pausedSeconds == 70)
    }

    @Test func activeTimeLeavesOutPauses() {
        var clock = WorkoutClock(workoutID: "w")
        clock.togglePause(at: start.addingTimeInterval(600))
        clock.togglePause(at: start.addingTimeInterval(900))

        #expect(clock.activeTime(since: start, at: start.addingTimeInterval(1_200)) == 900)
    }

    @Test func addingRestExtendsTheTimer() {
        var clock = WorkoutClock(workoutID: "w")
        clock.startRest(seconds: 60, at: start)

        clock.addRest(seconds: 15, at: start.addingTimeInterval(10))

        #expect(clock.restEndsAt == start.addingTimeInterval(75))
        #expect(clock.restTotalSeconds == 75)
    }

    @Test func addingRestAfterItEndedStartsANewOne() {
        var clock = WorkoutClock(workoutID: "w")
        clock.startRest(seconds: 60, at: start)

        clock.addRest(seconds: 15, at: start.addingTimeInterval(120))

        #expect(clock.restEndsAt == start.addingTimeInterval(135))
        #expect(clock.restTotalSeconds == 15)
    }

    @Test func removingRestShortensItAndEndsItWhenNothingIsLeft() {
        var clock = WorkoutClock(workoutID: "w")
        clock.startRest(seconds: 60, at: start)

        clock.adjustRest(by: -15, at: start)
        #expect(clock.restEndsAt == start.addingTimeInterval(45))
        #expect(clock.restTotalSeconds == 45)

        clock.adjustRest(by: -15, at: start.addingTimeInterval(40))
        #expect(clock.restEndsAt == nil)
    }
}
