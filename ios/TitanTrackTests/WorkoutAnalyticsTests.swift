import Foundation
import Testing
@testable import TitanTrack

struct WorkoutAnalyticsTests {
    private let day = 86_400.0

    private func done(_ reps: Int, _ weight: Double) -> WorkoutSet {
        WorkoutSet(reps: reps, weight: weight, completed: true)
    }

    @Test func volumePointsAreTheLastTenOldestFirst() {
        let now = Date.now
        // Newest first, the way history is stored.
        let history = (0..<12).map { index in
            Fixtures.session(on: now.addingTimeInterval(-Double(index) * day), sets: [done(1, Double(index))])
        }

        let points = WorkoutAnalytics.volumePoints(in: history)

        #expect(points.map(\.volume) == [9, 8, 7, 6, 5, 4, 3, 2, 1, 0])
        #expect(points.last?.id == history[0].id)
        #expect(WorkoutAnalytics.totalVolume(in: history) == 66)
    }

    @Test func missedAndOpenSetsNeverCount() {
        let missed = WorkoutSet(reps: 0, weight: 50, completed: true, missed: true)
        let open = WorkoutSet(reps: 8, weight: 50)
        let session = Fixtures.session(on: .now, sets: [done(10, 40), missed, open])

        #expect(WorkoutAnalytics.totalVolume(in: [session]) == 400)
        #expect(WorkoutAnalytics.muscleGroupCounts(in: [session]) { _ in nil } == [MuscleGroupCount(group: .chest, sets: 1)])
    }

    @Test func muscleGroupsKeepTheirOrderAndFallBackToTheCatalog() {
        let session = WorkoutSession(
            name: "Mixed",
            exercises: [
                LoggedExercise(exerciseId: "a", name: "curl", muscleGroup: "Arms", sets: [done(8, 20), done(8, 20), done(8, 20)]),
                LoggedExercise(exerciseId: "b", name: "old log", muscleGroup: nil, sets: [done(8, 40)]),
                LoggedExercise(exerciseId: "c", name: "run", muscleGroup: "Cardio", sets: [done(1, 0)]),
                LoggedExercise(exerciseId: "d", name: "dip", muscleGroup: "Chest", sets: [WorkoutSet()]),
            ]
        )

        let counts = WorkoutAnalytics.muscleGroupCounts(in: [session]) { $0 == "b" ? "Back" : nil }

        #expect(counts.map(\.group) == [.back, .arms, .other])
        #expect(counts.map(\.sets) == [1, 3, 1])
    }

    @Test func weighInsAreSortedAndUnreadableDatesSkipped() {
        let log = [
            BodyweightEntry(id: "2", date: "2026-12-22T09:03:14.565Z", weight: 70),
            BodyweightEntry(id: "x", date: "not a date", weight: 1),
            BodyweightEntry(id: "1", date: "2026-12-13T09:00:00.000Z", weight: 69.5),
        ]

        #expect(WorkoutAnalytics.weightPoints(in: log).map(\.id) == ["1", "2"])
    }
}
