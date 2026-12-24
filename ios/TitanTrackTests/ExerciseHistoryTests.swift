import Foundation
import Testing
@testable import TitanTrack

struct ExerciseHistoryTests {
    private let day = 86_400.0

    private func set(_ reps: Int, _ weight: Double, warmup: Bool? = nil) -> WorkoutSet {
        WorkoutSet(reps: reps, weight: weight, completed: true, warmup: warmup)
    }

    @Test func findsTheRecordsAndWhenTheyHappened() throws {
        let now = Date.now
        let sessions = [
            Fixtures.session(on: now.addingTimeInterval(-day), sets: [set(3, 60), set(8, 50)]),
            Fixtures.session(on: now.addingTimeInterval(-5 * day), sets: [set(20, 100, warmup: true), set(10, 50)]),
            Fixtures.session(on: now.addingTimeInterval(-9 * day), sets: [set(3, 60)]),
            Fixtures.session(on: now, sets: [set(5, 200)], exerciseID: "other"),
        ]
        let history = ExerciseHistory(exerciseID: "0025", sessions: sessions)

        #expect(history.entries.map(\.id) == [sessions[0].id, sessions[1].id, sessions[2].id])
        // Same set twice: the first day keeps the record.
        let heaviest = try #require(history.heaviest)
        #expect(heaviest.set.weight == 60)
        #expect(heaviest.date == sessions[2].startDate)
        // 50 × 10 (66.7) beats 60 × 3 (66).
        #expect(history.strongest?.set.reps == 10)
        #expect(history.mostReps?.set.reps == 10)
        #expect(history.isBodyweightOnly == false)
    }

    @Test func aRecordMustBeatEveryPastSet() {
        let history = ExerciseHistory(exerciseID: "0025", sessions: [Fixtures.session(on: .now, sets: [set(6, 50)])])
        #expect(history.isRecord(set(7, 50)))
        #expect(history.isRecord(set(6, 50)) == false)
        #expect(history.isRecord(set(20, 50, warmup: true)) == false)
        #expect(history.isRecord(WorkoutSet(reps: 9, weight: 50)) == false)
        #expect(ExerciseHistory(exerciseID: "0025", sessions: []).isRecord(set(7, 50)) == false)
    }

    @Test func listsEachLoggedExerciseOnceNewestFirst() {
        let old = Fixtures.session(on: .now.addingTimeInterval(-3 * day), sets: [set(6, 0)], exerciseID: "0652")
        let sessions = [Fixtures.session(on: .now.addingTimeInterval(-6 * day), sets: [set(6, 50)]), old, Fixtures.session(on: .now, sets: [set(6, 50)])]
        #expect(WorkoutHistory.loggedExercises(in: sessions).map(\.exerciseId) == ["0025", "0652"])
        #expect(ExerciseHistory(exerciseID: "0652", sessions: sessions).isBodyweightOnly)
    }
}
