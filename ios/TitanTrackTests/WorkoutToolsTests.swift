import Foundation
import Testing
@testable import TitanTrack

/// Deload sets, backup exercises, copying and undoing.
struct WorkoutToolsTests {
    private let backup = BackupExercise(exerciseId: "0100", name: "chest press machine", muscleGroup: "Chest")

    private var template: WorkoutTemplate {
        var bench = Fixtures.bench
        bench.backup = backup
        return WorkoutTemplate(id: "tpl", name: "Upper", exercises: [bench, Fixtures.curl])
    }

    private func done(_ reps: Int, _ weight: Double) -> WorkoutSet {
        WorkoutSet(reps: reps, weight: weight, completed: true)
    }

    @Test func deloadKeepsTheWeightsAndHalvesTheSets() {
        let history = [Fixtures.session(on: .now.addingTimeInterval(-86_400), sets: [done(6, 50), done(6, 50), done(5, 50), done(5, 50)])]
        let session = WorkoutSession.from(template, history: history, isDeload: true)

        #expect(session.isDeload)
        #expect(session.exercises[0].sets.map(\.weight) == [50, 50])
        // One set can't be halved.
        #expect(session.exercises[1].sets.count == 1)
    }

    @Test func nextWorkoutStartsFromTheLastNormalOne() {
        var deload = Fixtures.session(on: .now.addingTimeInterval(-86_400), sets: [done(7, 50), done(7, 50)])
        deload.deload = true
        let normal = Fixtures.session(on: .now.addingTimeInterval(-8 * 86_400), sets: [done(7, 55), done(7, 55), done(6, 55)])
        let history = ExerciseHistory(exerciseID: "0025", sessions: [deload, normal])

        #expect(history.last?.id == normal.id)
        #expect(WorkoutSession.from(template, history: [deload, normal]).exercises[0].sets.map(\.weight) == [55, 55, 55, 55])
    }

    @Test func suggestionsIgnoreTheDeloadWeek() {
        var deload = Fixtures.session(on: .now.addingTimeInterval(-86_400), sets: [done(7, 50), done(7, 50)])
        deload.deload = true
        let target = ExerciseTarget(reps: "5–7")

        #expect(WeightSuggestion(history: ExerciseHistory(exerciseID: "0025", sessions: [deload]), target: target, equipment: "barbell") == nil)
        deload.deload = nil
        #expect(WeightSuggestion(history: ExerciseHistory(exerciseID: "0025", sessions: [deload]), target: target, equipment: "barbell") != nil)
    }

    @Test func backupSwapsInAndBack() {
        let history = [Fixtures.session(on: .now.addingTimeInterval(-86_400), sets: [done(8, 35)], exerciseID: "0100")]
        var session = WorkoutSession.from(template, history: history)
        let id = session.exercises[0].id

        session.swapWithBackup(id: id, history: history)
        #expect(session.exercises[0].exerciseId == "0100")
        #expect(session.exercises[0].isBackup == true)
        #expect(session.exercises[0].sets.map(\.weight) == [35, 35, 35, 35])
        #expect(session.exercises[0].target == Fixtures.bench.target)

        session.swapWithBackup(id: id, history: history)
        #expect(session.exercises[0].exerciseId == "0025")
        #expect(session.exercises[0].backup == backup)
        #expect(session.exercises[0].isBackup == nil)
    }

    @Test func finishedWorkoutsDoNotKeepTheBackup() {
        var session = WorkoutSession.from(template)
        session.exercises[0].isBackup = true
        let finished = session.finished(at: .now, pausedSeconds: 0)

        #expect(finished.exercises.allSatisfy { $0.backup == nil && $0.isBackup == nil })
    }

    @Test func routineKeepsItsBackupWhenSaved() throws {
        let decoded = try JSONDecoder().decode(WorkoutTemplate.self, from: JSONEncoder().encode(template))

        #expect(decoded.exercises.map(\.backup) == [backup, nil])
    }

    @Test func copyAddsTheSameSetBelowStillToDo() throws {
        var session = Fixtures.session(on: .now, sets: [done(6, 50), done(5, 45)])
        let exercise = session.exercises[0]
        session.copySet(id: exercise.sets[0].id, inExercise: exercise.id)

        let sets = session.exercises[0].sets
        #expect(sets.map(\.weight) == [50, 50, 45])
        #expect(sets.map(\.completed) == [true, false, true])
        #expect(Set(sets.map(\.id)).count == 3)
    }

    @Test func undoPutsThingsBackWhereTheyWere() {
        let original = WorkoutSession.from(template)
        let bench = original.exercises[0]
        var session = original

        session.removeSet(id: bench.sets[1].id, fromExercise: bench.id)
        session.restore(.set(bench.sets[1], index: 1, exerciseID: bench.id))
        #expect(session == original)

        session.removeExercise(id: bench.id)
        session.restore(.exercise(bench, index: 0))
        #expect(session == original)

        // Twice changes nothing.
        session.restore(.exercise(bench, index: 0))
        #expect(session == original)
    }

    @Test func tickAllSkipsEmptySets() {
        var session = Fixtures.session(on: .now, sets: [WorkoutSet(reps: 6, weight: 50), WorkoutSet(reps: 0, weight: 0)])
        session.completeOpenSets()

        #expect(session.exercises[0].sets.map(\.completed) == [true, false])
    }
}
