import Foundation
import Testing
@testable import TitanTrack

struct WidgetPublisherTests {
    @Test func snapshotHasThePlanAndTheLatestWorkout() throws {
        var program = Program.empty()
        program.days[6].templateId = Fixtures.upperA.id
        let older = Fixtures.session(on: .now.addingTimeInterval(-86_400), sets: [])
        var newer = Fixtures.session(on: .now, sets: [WorkoutSet(reps: 6, weight: 40, completed: true)])
        newer.durationMinutes = 69
        let state = AppState(history: [older, newer], templates: [Fixtures.upperA], program: program)

        let snapshot = WidgetPublisher.snapshot(from: state)

        let saturday = try #require(snapshot.days.first { $0.weekday == 6 })
        #expect(saturday.routineName == "Bulk · Upper A")
        #expect(saturday.exerciseNames == ["barbell bench press", "barbell curl"])
        #expect(snapshot.days.first { $0.weekday == 0 }?.routineName == nil)
        #expect(snapshot.lastWorkout?.workingSets == 1)
        #expect(snapshot.lastWorkout?.durationMinutes == 69)
        #expect(snapshot.isDone(on: .now))
    }

    @Test func editingAPastWorkoutIsNotShownAsInProgress() {
        var past = Fixtures.session(on: .now, sets: [])
        past.isEditingPast = true

        let snapshot = WidgetPublisher.snapshot(from: AppState(activeWorkout: past))

        #expect(snapshot.activeWorkout == nil)
    }
}
