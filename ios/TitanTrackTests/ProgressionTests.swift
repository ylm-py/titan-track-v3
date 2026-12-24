import Foundation
import Testing
@testable import TitanTrack

/// The same cases as `scripts/training.test.mjs`, so both apps give the same advice.
struct ProgressionTests {
    private let day = 86_400.0

    private func set(_ reps: Int, _ weight: Double, done: Bool = true) -> WorkoutSet {
        WorkoutSet(reps: reps, weight: weight, completed: done)
    }

    /// Newest first.
    private func history(_ workouts: [[WorkoutSet]]) -> ExerciseHistory {
        ExerciseHistory(exerciseID: "0025", sessions: workouts.enumerated().map { index, sets in
            Fixtures.session(on: .now.addingTimeInterval(-Double(index + 1) * day), sets: sets)
        })
    }

    private func suggest(_ workouts: [[WorkoutSet]], reps: String? = "5–7", equipment: String = "barbell") -> WeightSuggestion? {
        WeightSuggestion(history: history(workouts), target: ExerciseTarget(reps: reps), equipment: equipment)
    }

    @Test(arguments: [
        ("5–7", 5, 7), ("8-10", 8, 10), ("10", 10, 10), ("10 each leg", 10, 10), ("8 – 12 reps", 8, 12),
    ])
    func readsTargetReps(text: String, lower: Int, upper: Int) throws {
        let range = try #require(RepRange(text))
        #expect(range.lower == lower)
        #expect(range.upper == upper)
    }

    @Test(arguments: ["max", "30 s", "30–45 sec", "", "2 min"])
    func ignoresTargetsWithoutReps(text: String) {
        #expect(RepRange(text) == nil)
    }

    @Test func moreWeightWhenEverySetReachedTheTop() throws {
        let range = try #require(RepRange("5–7"))
        #expect(suggest([[set(7, 55), set(7, 55), set(8, 55), set(7, 55)]]) == .increase(weight: 57.5, reps: range))
        // Lighter sets on the way up are fine while half of the sets are at the top weight.
        #expect(suggest([[set(5, 40), set(5, 50), set(7, 55), set(7, 55)]]) == .increase(weight: 57.5, reps: range))
    }

    @Test func sameWeightWhenASetFellShort() {
        #expect(suggest([[set(7, 55), set(7, 55), set(6, 55)]]) == nil)
        #expect(suggest([[set(7, 55), set(7, 55), set(7, 55, done: false)]]) == nil)
        #expect(suggest([[set(7, 55), WorkoutSet(weight: 55, missed: true)]]) == nil)
        #expect(suggest([[set(5, 40), set(5, 45), set(7, 55)]]) == nil)
        #expect(suggest([[set(7, 55)]], reps: nil) == nil)
        #expect(suggest([]) == nil)
        // No weight was logged: more reps come first.
        #expect(suggest([[set(12, 0), set(12, 0)]], equipment: "body weight") == nil)
    }

    @Test func lighterAfterThreeWorkoutsWithoutProgress() {
        let stuck = [set(6, 55), set(5, 55)]
        #expect(suggest([stuck, stuck, stuck]) == .lighten(weight: 47.5))
        #expect(suggest([stuck, stuck]) == nil)
        // One more rep is progress.
        #expect(suggest([[set(6, 55), set(6, 55)], stuck, stuck]) == nil)
        // A workout cut short says nothing.
        #expect(suggest([[set(6, 55), set(5, 55, done: false)], stuck, stuck]) == nil)
        // Already lighter last time.
        #expect(suggest([[set(6, 47.5), set(6, 47.5)], stuck, stuck]) == nil)
    }

    @Test func stepsDependOnTheEquipment() {
        #expect(WeightSuggestion.step(for: "dumbbell", at: 8) == 1)
        #expect(WeightSuggestion.step(for: "dumbbell", at: 18) == 2)
        #expect(WeightSuggestion.step(for: "cable", at: 41.3) == 2.5)
        #expect(suggest([[set(7, 20), set(7, 20)]], equipment: "assisted") == nil)
    }

    @Test func usingASuggestionLeavesDoneSetsAndWarmupsAlone() throws {
        let suggestion = WeightSuggestion.increase(weight: 57.5, reps: try #require(RepRange("5–7")))
        var session = Fixtures.session(on: .now, sets: [
            WorkoutSet(reps: 10, weight: 20, warmup: true), set(7, 55), set(7, 55, done: false), set(7, 55, done: false),
        ])
        session.apply(suggestion, toExercise: session.exercises[0].id)

        #expect(session.exercises[0].sets.map(\.weight) == [20, 55, 57.5, 57.5])
        #expect(session.exercises[0].sets.map(\.reps) == [10, 7, 5, 5])
        #expect(suggestion.changes(session.exercises[0].sets[3]) == false)
    }
}
