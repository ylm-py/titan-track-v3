import Foundation
import Testing
@testable import TitanTrack

struct WarmupTests {
    private let day = 86_400.0

    private func done(_ reps: Int, _ weight: Double, warmup: Bool? = nil) -> WorkoutSet {
        WorkoutSet(reps: reps, weight: weight, completed: true, warmup: warmup)
    }

    @Test func warmupsNeverCount() {
        let session = Fixtures.session(on: .now, sets: [done(10, 20, warmup: true), done(6, 50)])

        #expect(session.volume == 300)
        #expect(session.workingSetCount == 1)
        #expect(session.totalSetCount == 1)
        #expect(WorkoutHistory.lastSets(for: "0025", in: [session]).map(\.weight) == [50])
        #expect(WorkoutAnalytics.muscleGroupCounts(in: [session]) { _ in nil } == [MuscleGroupCount(group: .chest, sets: 1)])
    }

    @Test func aNewWorkoutStartsWithLastTimesWarmups() {
        let last = Fixtures.session(on: .now.addingTimeInterval(-day), sets: [done(10, 20, warmup: true), done(6, 50), done(5, 50)])

        let sets = WorkoutSession.from(Fixtures.upperA, history: [last]).exercises[0].sets

        // One warm-up, then the four sets of the routine.
        #expect(sets.map(\.isWarmup) == [true, false, false, false, false])
        #expect(sets.map(\.weight) == [20, 50, 50, 50, 50])
        #expect(sets.filter(\.isOpen).count == 5)
    }

    @Test func addsWarmupsBeforeTheRealSetsAtHalfTheWeight() throws {
        var session = Fixtures.session(on: .now, sets: [WorkoutSet(reps: 6, weight: 55)])
        let id = session.exercises[0].id
        session.addWarmup(toExercise: id)
        session.addWarmup(toExercise: id)

        #expect(session.exercises[0].sets.map(\.isWarmup) == [true, true, false])
        #expect(session.exercises[0].sets.map(\.weight) == [27.5, 27.5, 55])

        let first = session.exercises[0].sets[0].id
        session.toggleWarmup(id: first, inExercise: id)
        #expect(session.exercises[0].sets[0].warmup == nil)
    }

    @Test func aSkippedWarmupDoesNotHoldUpTheWorkout() {
        let warmup = WorkoutSet(reps: 10, weight: 20, warmup: true)
        var exercise = LoggedExercise(exerciseId: "0025", name: "bench", muscleGroup: "Chest", sets: [warmup, WorkoutSet(reps: 6, weight: 50), WorkoutSet(reps: 6, weight: 50)])
        #expect(exercise.nextSet?.id == warmup.id)

        exercise.sets[1].completed = true
        #expect(exercise.nextSet?.id == exercise.sets[2].id)

        exercise.sets[2].completed = true
        #expect(exercise.nextSet == nil)
    }

    @Test func savingARoutineLeavesWarmupsOut() {
        let session = Fixtures.session(on: .now, sets: [done(10, 20, warmup: true), done(6, 50), done(6, 50)])
        #expect(WorkoutTemplate.from(session, named: "A").exercises[0].targetSets == 2)
    }

    @Test func oldSetsWithoutTheFieldStillLoad() throws {
        let json = Data(#"{"id":"s","reps":5,"weight":40,"completed":true}"#.utf8)
        let set = try JSONDecoder().decode(WorkoutSet.self, from: json)
        #expect(set.isWarmup == false)
        #expect(set.isWorking)
        // Not written when empty, so the website sees the same document as before.
        let encoded = String(decoding: try JSONEncoder().encode(set), as: UTF8.self)
        #expect(encoded.contains("warmup") == false)
    }
}
