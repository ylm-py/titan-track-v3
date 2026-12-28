import Foundation
import Testing
@testable import TitanTrack

/// Two devices editing the same account.
struct StateMergeTests {
    private static func workout(_ id: String, day: Int, name: String = "Upper A") -> WorkoutSession {
        WorkoutSession(id: id, date: "2026-12-\(day)T18:00:00.000Z", name: name)
    }

    private static func weighIn(_ day: Int, _ weight: Double) -> BodyweightEntry {
        BodyweightEntry(id: "bw_\(day)", date: "2026-12-\(day)T07:00:00.000Z", weight: weight)
    }

    private let base = AppState(
        profile: UserProfile(name: "Sam", age: 30, height: 180, weight: 70, goalWeight: 75),
        history: [workout("b", day: 16), workout("a", day: 12)],
        templates: [Fixtures.upperA],
        bodyweightLog: [weighIn(12, 70), weighIn(16, 70.5)]
    )

    @Test func workoutsFromBothDevicesAreKept() {
        var local = base, remote = base
        local.history.insert(Self.workout("phone", day: 18), at: 0)
        remote.history.insert(Self.workout("web", day: 20), at: 0)
        let merged = AppState.merged(base: base, local: local, remote: remote)
        #expect(merged.history.map(\.id) == ["web", "phone", "b", "a"])
    }

    /// What happened in December: a correction and two weigh-ins disappeared.
    @Test func anOldCopyDoesNotUndoNewerChanges() {
        var remote = base
        remote.history[0].name = "Corrected"
        remote.bodyweightLog.append(Self.weighIn(22, 71))
        var local = base
        local.templates[0].name = "Renamed here"
        let merged = AppState.merged(base: base, local: local, remote: remote)
        #expect(merged.history[0].name == "Corrected")
        #expect(merged.bodyweightLog.map(\.weight) == [70, 70.5, 71])
        #expect(merged.templates[0].name == "Renamed here")
    }

    @Test func deletionsOnEitherSideAreKept() {
        var local = base, remote = base
        local.bodyweightLog.removeFirst()
        remote.history.removeLast()
        let merged = AppState.merged(base: base, local: local, remote: remote)
        #expect(merged.bodyweightLog == [Self.weighIn(16, 70.5)])
        #expect(merged.history.map(\.id) == ["b"])
    }

    @Test func anEditWinsOverADeletion() {
        var edited = base, deleted = base
        edited.history[0].name = "Edited"
        deleted.history.removeFirst()
        #expect(AppState.merged(base: base, local: edited, remote: deleted).history.map(\.name) == ["Edited", "Upper A"])
        #expect(AppState.merged(base: base, local: deleted, remote: edited).history.map(\.name) == ["Edited", "Upper A"])
    }

    @Test func thisPhoneWinsWhenBothChangedTheSameThing() {
        var local = base, remote = base
        local.bodyweightLog[1].weight = 70.8
        remote.bodyweightLog[1].weight = 70.2
        #expect(AppState.merged(base: base, local: local, remote: remote).bodyweightLog[1].weight == 70.8)
    }

    @Test func profileFieldsMergeOneByOne() {
        var local = base, remote = base
        local.profile?.goalWeight = 80
        remote.profile?.height = 183
        let profile = AppState.merged(base: base, local: local, remote: remote).profile
        #expect(profile?.goalWeight == 80)
        #expect(profile?.height == 183)
    }

    @Test func aWorkoutFinishedElsewhereIsNotOpenAgain() {
        var start = base
        start.activeWorkout = Self.workout("live", day: 20)
        var local = start, remote = start
        local.activeWorkout?.name = "Edited while offline"
        remote.activeWorkout = nil
        remote.history.insert(Self.workout("live", day: 20), at: 0)
        let merged = AppState.merged(base: start, local: local, remote: remote)
        #expect(merged.activeWorkout == nil)
        #expect(merged.history.map(\.id) == ["live", "b", "a"])
    }

    @Test func aPastWorkoutStaysOpenWhileEdited() {
        var local = base, remote = base
        local.activeWorkout = Self.workout("b", day: 16)
        local.activeWorkout?.isEditingPast = true
        remote.bodyweightLog.append(Self.weighIn(22, 71))
        #expect(AppState.merged(base: base, local: local, remote: remote).activeWorkout?.id == "b")
    }
}
