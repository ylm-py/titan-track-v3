import Testing
@testable import TitanTrack

struct TargetFormatterTests {
    @Test(arguments: zip([45, 60, 90, 120, 150], ["45s", "1 min", "1:30", "2 min", "2:30"]))
    func restText(seconds: Int, expected: String) {
        #expect(TargetFormatter.rest(seconds) == expected)
    }

    @Test func fullSummary() {
        let target = ExerciseTarget(reps: "5–7", restSeconds: 180, note: "start 40–50 kg")
        #expect(TargetFormatter.summary(sets: 4, target: target) == "4 × 5–7 · rest 3 min · start 40–50 kg")
    }

    @Test func summaryWithoutReps() {
        #expect(TargetFormatter.summary(sets: 3, target: ExerciseTarget(restSeconds: 90)) == "3 sets · rest 1:30")
    }

    @Test func emptyTargetHasNoSummary() {
        #expect(TargetFormatter.summary(sets: 3, target: ExerciseTarget(reps: "  ", restSeconds: 0)) == "")
        #expect(TargetFormatter.summary(sets: 3, target: nil) == "")
    }

    @Test func amountReadsLikeASentence() {
        #expect(TargetFormatter.amount(sets: 4, reps: "6–8") == "4 sets of 6–8 reps")
        #expect(TargetFormatter.amount(sets: 1, reps: "5") == "1 set of 5 reps")
        #expect(TargetFormatter.amount(sets: 3, reps: "10 each leg") == "3 sets of 10 each leg")
        #expect(TargetFormatter.amount(sets: 3, reps: nil) == "3 sets")
    }
}
