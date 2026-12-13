import Foundation
import Testing
@testable import TitanTrack

struct WorkoutSessionEditingTests {
    @Test func startingFromRoutineCopiesSetsAndCleanTargets() throws {
        let session = WorkoutSession.from(Fixtures.upperA)

        #expect(session.name == "Bulk · Upper A")
        #expect(session.exercises.count == 2)
        let bench = try #require(session.exercises.first)
        #expect(bench.sets.count == 4)
        #expect(bench.sets.allSatisfy { $0.completed == false && $0.reps == 0 })
        #expect(bench.target == ExerciseTarget(reps: "5–7", restSeconds: 180, note: "start 40–50 kg"))
    }

    @Test func routineExerciseWithoutTargetGetsOneSetAndNoTarget() throws {
        let session = WorkoutSession.from(Fixtures.upperA)
        let curl = try #require(session.exercises.last)

        #expect(curl.sets.count == 1)
        #expect(curl.target == nil)
    }

    @Test(arguments: [
        (reps: 6, expected: SetToggleResult.completed, completed: true, missed: false),
        (reps: 0, expected: SetToggleResult.missed, completed: false, missed: true),
    ])
    func tickingASet(reps: Int, expected: SetToggleResult, completed: Bool, missed: Bool) throws {
        var session = WorkoutSession.from(Fixtures.upperA)
        let exercise = try #require(session.exercises.first)
        let setID = exercise.sets[0].id
        session.exercises[0].sets[0].reps = reps

        let result = session.toggleSet(id: setID, inExercise: exercise.id)

        #expect(result == expected)
        #expect(session.exercises[0].sets[0].completed == completed)
        #expect(session.exercises[0].sets[0].isMissed == missed)
    }

    @Test func tickingADoneOrMissedSetAgainClearsIt() throws {
        var session = WorkoutSession.from(Fixtures.upperA)
        let exercise = try #require(session.exercises.first)
        let setID = exercise.sets[0].id
        session.toggleSet(id: setID, inExercise: exercise.id)

        let result = session.toggleSet(id: setID, inExercise: exercise.id)

        #expect(result == .cleared)
        #expect(session.exercises[0].sets[0].completed == false)
        #expect(session.exercises[0].sets[0].isMissed == false)
    }

    @Test func missedSetsDoNotCount() {
        let session = Fixtures.session(on: .now, sets: [
            WorkoutSet(reps: 6, weight: 40, completed: true),
            WorkoutSet(reps: 6, weight: 40, completed: true),
            WorkoutSet(reps: 0, weight: 40, completed: false, missed: true),
            WorkoutSet(reps: 0, weight: 0, completed: true),
        ])

        #expect(session.workingSetCount == 2)
        #expect(session.volume == 480)
    }

    @Test func movingExercisesStopsAtTheEnds() throws {
        var session = WorkoutSession.from(Fixtures.upperA)
        let first = try #require(session.exercises.first?.id)

        session.moveExercise(id: first, by: -1)
        #expect(session.exercises.first?.id == first)

        session.moveExercise(id: first, by: 1)
        #expect(session.exercises.last?.id == first)

        session.moveExercise(id: first, by: 1)
        #expect(session.exercises.last?.id == first)
    }

    @Test func swappingKeepsPositionSetCountAndTarget() throws {
        var session = WorkoutSession.from(Fixtures.upperA)
        let bench = try #require(session.exercises.first)
        session.exercises[0].sets[0] = WorkoutSet(reps: 6, weight: 40, completed: true)

        session.replaceExercise(id: bench.id, with: Fixtures.exercise("0293", "dumbbell bench press"))

        let swapped = try #require(session.exercises.first)
        #expect(swapped.exerciseId == "0293")
        #expect(swapped.name == "dumbbell bench press")
        #expect(swapped.sets.count == 4)
        #expect(swapped.sets.allSatisfy { $0.completed == false })
        #expect(swapped.target == bench.target)
    }

    @Test func swappingToAnExerciseAlreadyInTheWorkoutDoesNothing() throws {
        var session = WorkoutSession.from(Fixtures.upperA)
        let before = session
        let bench = try #require(session.exercises.first)

        session.replaceExercise(id: bench.id, with: Fixtures.exercise("0031", "barbell curl"))

        #expect(session == before)
    }

    @Test func addedSetCopiesThePreviousOne() throws {
        var session = WorkoutSession.from(Fixtures.upperA)
        let bench = try #require(session.exercises.first)
        session.exercises[0].sets[3] = WorkoutSet(reps: 7, weight: 45, completed: true)

        session.addSet(toExercise: bench.id)

        let added = try #require(session.exercises[0].sets.last)
        #expect(added.reps == 7)
        #expect(added.weight == 45)
        #expect(added.completed == false)
    }

    @Test func finishingSubtractsPausedTime() {
        let start = Date(timeIntervalSince1970: 1_000_000)
        let session = Fixtures.session(on: start, sets: [WorkoutSet()])

        let finished = session.finished(at: start.addingTimeInterval(70 * 60), pausedSeconds: 10 * 60)

        #expect(finished.durationMinutes == 60)
    }

    @Test func finishingRightAwayCountsOneMinute() {
        let start = Date.now
        let finished = Fixtures.session(on: start, sets: [WorkoutSet()]).finished(at: start)

        #expect(finished.durationMinutes == 1)
    }

    @Test func finishingAPastEditKeepsItsDuration() {
        var session = Fixtures.session(on: .now.addingTimeInterval(-86_400), sets: [WorkoutSet()])
        session.durationMinutes = 69
        session.isEditingPast = true

        let finished = session.finished()

        #expect(finished.durationMinutes == 69)
        #expect(finished.isEditingPast == nil)
    }

    @Test func currentExerciseFollowsTheOneBeingTrained() {
        let session = WorkoutSession(
            date: ISODate.string(from: .now),
            name: "Lower A",
            exercises: [
                LoggedExercise(exerciseId: "a", name: "squat", muscleGroup: "Legs", sets: [WorkoutSet(), WorkoutSet()]),
                LoggedExercise(exerciseId: "b", name: "calf raise", muscleGroup: "Legs", sets: [WorkoutSet(completed: true), WorkoutSet()]),
                LoggedExercise(exerciseId: "c", name: "sit-up", muscleGroup: "Core", sets: [WorkoutSet()]),
            ]
        )
        let calf = session.exercises[1]

        #expect(session.currentExercise?.name == "squat")
        #expect(session.currentExercise(preferring: calf.id)?.name == "calf raise")

        var done = session
        done.exercises[1].sets[1].completed = true
        #expect(done.currentExercise(preferring: calf.id)?.name == "sit-up")
    }

    @Test func newWorkoutStartsWithLastTimesNumbers() {
        let last = Fixtures.session(
            on: .now.addingTimeInterval(-86_400 * 7),
            sets: [
                WorkoutSet(reps: 6, weight: 50, completed: true),
                WorkoutSet(reps: 5, weight: 50, completed: true),
                WorkoutSet(reps: 0, weight: 50, completed: true, missed: true),
            ]
        )

        let session = WorkoutSession.from(Fixtures.upperA, history: [last])
        let bench = session.exercises[0].sets

        #expect(bench.count == 4)
        #expect(bench.map(\.weight) == [50, 50, 50, 50])
        #expect(bench.map(\.reps) == [6, 5, 5, 5])
        #expect(bench.allSatisfy { $0.completed == false })
        #expect(session.exercises[1].sets.allSatisfy { $0.weight == 0 && $0.reps == 0 })
    }

    @Test func aSetBeatsLastTimeWithMoreWeightOrMoreReps() {
        let last = WorkoutSet(reps: 8, weight: 30)

        #expect(WorkoutSet(reps: 6, weight: 32.5).beats(last))
        #expect(WorkoutSet(reps: 9, weight: 30).beats(last))
        #expect(WorkoutSet(reps: 8, weight: 30).beats(last) == false)
        #expect(WorkoutSet(reps: 12, weight: 25).beats(last) == false)
    }
}
