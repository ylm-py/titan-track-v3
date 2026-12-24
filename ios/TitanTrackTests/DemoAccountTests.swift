#if targetEnvironment(simulator)
import Foundation
import Testing
@testable import TitanTrack

struct DemoAccountTests {
    @Test func hasDataForEveryScreen() {
        let state = DemoAccount.state()

        #expect(state.history.count == 15)
        #expect(state.templates.count == 3)
        #expect(state.profile != nil)
        #expect(WorkoutAnalytics.weightPoints(in: state.bodyweightLog).count == 6)
        #expect(state.program?.day(for: WorkoutHistory.weekday(of: .now))?.templateId != nil)
        #expect(WorkoutHistory.todaysWorkout(in: state.history) == nil)
        #expect(state.history.map(\.startDate) == state.history.map(\.startDate).sorted(by: >))
    }

    @Test func volumesNeedRounding() {
        let volumes = DemoAccount.state().history.map(\.volume)

        // Without messy sums the demo could not show a formatting bug.
        #expect(volumes.contains { "\($0)".count > 8 })
    }

    @Test func oldLogsFindTheirGroupInTheDemoCatalog() {
        let groups = Dictionary(uniqueKeysWithValues: DemoAccount.catalog.map { ($0.id, $0.muscleGroup) })
        let counts = WorkoutAnalytics.muscleGroupCounts(in: DemoAccount.state().history) { groups[$0] }

        #expect(counts.map(\.group) == [.chest, .back, .legs, .shoulders, .core, .arms])
        #expect(counts.reduce(0) { $0 + $1.sets } == 210)
    }

    @MainActor @Test func storeOpensItWithoutAnAccount() {
        let store = StateStore()
        store.connect(uid: DemoAccount.uid)
        #expect(store.isLoaded)
        #expect(store.state.history.count == 15)

        store.disconnect()
        #expect(store.state == AppState())
    }
}
#endif
