import Foundation
import Testing
@testable import TitanTrack

/// Saving must never replace cloud data with an old or empty copy.
@MainActor
struct StateStoreTests {
    private let folder = URL.temporaryDirectory.appending(path: UUID().uuidString)
    private let old = AppState(history: [WorkoutSession(id: "a", date: "2026-12-12T18:00:00.000Z", name: "Upper A")])

    private func makeStore(_ cloud: FakeCloud) -> StateStore {
        // Tests call `saveNow`; the timer must not fire on its own.
        StateStore(cloud: cloud, folder: folder, saveDelay: .seconds(600))
    }

    private func logWeight(_ weight: Double, in store: StateStore) {
        store.update { $0.logBodyweight(weight, on: .now) }
    }

    @Test func aNewPhoneWithoutSignalDoesNotEmptyTheAccount() async {
        let cloud = FakeCloud(document: old)
        let store = makeStore(cloud)
        store.connect(uid: "u")
        cloud.send(.missing(isFromCache: true))
        #expect(store.isLoaded)
        logWeight(70, in: store)
        await store.saveNow()
        #expect(cloud.document?.history == old.history)
        #expect(cloud.document?.bodyweightLog.count == 1)
        #expect(store.state == cloud.document)
    }

    @Test func aFailedLoadDoesNotEmptyTheAccount() async {
        let cloud = FakeCloud(document: old)
        let store = makeStore(cloud)
        store.connect(uid: "u")
        cloud.send(.failed(CocoaError(.fileReadUnknown)))
        logWeight(70, in: store)
        await store.saveNow()
        #expect(cloud.document?.history == old.history)
    }

    @Test func anOldCopyOnThePhoneDoesNotReplaceNewerData() async {
        var newer = old
        newer.history[0].name = "Corrected on the website"
        let cloud = FakeCloud(document: newer)
        let store = makeStore(cloud)
        store.connect(uid: "u")
        cloud.send(.data(old, isFromCache: true))
        logWeight(70, in: store)
        await store.saveNow()
        #expect(cloud.document?.history[0].name == "Corrected on the website")
        #expect(cloud.document?.bodyweightLog.count == 1)
    }

    @Test func editsWithoutSignalSurviveClosingTheApp() async {
        let cloud = FakeCloud(document: old)
        let first = makeStore(cloud)
        first.connect(uid: "u")
        cloud.sendDocument()
        cloud.isOnline = false
        logWeight(70, in: first)
        await first.saveNow()
        #expect(first.syncError == nil)
        #expect(cloud.document?.bodyweightLog.isEmpty == true)

        // Meanwhile another device logs a workout, then the app opens again with signal.
        cloud.document?.history.insert(WorkoutSession(id: "web", date: "2026-12-20T18:00:00.000Z", name: "Web"), at: 0)
        cloud.isOnline = true
        let second = makeStore(cloud)
        second.connect(uid: "u")
        #expect(second.state.bodyweightLog.count == 1)
        cloud.sendDocument()
        await second.saveNow()
        #expect(cloud.document?.bodyweightLog.count == 1)
        #expect(cloud.document?.history.map(\.id) == ["web", "a"])
        #expect(UnsavedChanges.load(uid: "u", in: folder) == nil)
    }

    @Test func aCloudChangeKeepsTheEditInProgress() {
        let cloud = FakeCloud(document: old)
        let store = makeStore(cloud)
        store.connect(uid: "u")
        cloud.sendDocument()
        logWeight(70, in: store)
        cloud.document?.history[0].name = "Changed on the website"
        cloud.sendDocument()
        #expect(store.state.bodyweightLog.count == 1)
        #expect(store.state.history[0].name == "Changed on the website")
    }

    @Test func nothingIsSavedWithoutAnEdit() async {
        let cloud = FakeCloud(document: old)
        let store = makeStore(cloud)
        store.connect(uid: "u")
        cloud.sendDocument()
        await store.saveNow()
        #expect(cloud.saveCount == 0)
    }

    @Test func unreadableDataIsNeverOverwritten() async {
        let cloud = FakeCloud(document: old)
        let store = makeStore(cloud)
        store.connect(uid: "u")
        cloud.send(.unreadable(CocoaError(.coderReadCorrupt)))
        logWeight(70, in: store)
        await store.saveNow()
        #expect(cloud.saveCount == 0)
        #expect(cloud.document == old)
    }

    @Test func deletingTheAccountLeavesNothingBehind() async throws {
        let cloud = FakeCloud(document: old)
        let store = makeStore(cloud)
        store.connect(uid: "u")
        cloud.sendDocument()
        logWeight(70, in: store)
        try await store.deleteAllData()
        store.disconnect()
        #expect(cloud.document == nil)
        #expect(UnsavedChanges.load(uid: "u", in: folder) == nil)
    }
}
