import FirebaseFirestore
import Foundation

/// Holds the user's data and keeps it in sync with `users/{uid}`, the same document
/// the web app reads and writes.
///
/// Every save reads the newest cloud copy first and joins the two (`AppState.merged`), so
/// an old copy on this phone never replaces newer data. Without signal, edits wait in a
/// file and are saved when the connection comes back.
@Observable
final class StateStore {
    private(set) var state = AppState()
    private(set) var isLoaded = false
    /// Shown to the user when sync fails.
    var syncError: String?
    /// Set when the saved data could not be read. Saving stays off so the app never
    /// overwrites data it did not understand.
    private(set) var isReadOnly = false

    /// Called after every change, local or remote.
    @ObservationIgnored var onChange: ((AppState) -> Void)?

    @ObservationIgnored private let cloud: any StateCloud
    @ObservationIgnored private let folder: URL
    @ObservationIgnored private let saveDelay: Duration
    @ObservationIgnored private var uid: String?
    /// The last cloud copy seen. `state` differs from it only by unsaved edits.
    @ObservationIgnored private var base: AppState?
    @ObservationIgnored private var stopListening: (() -> Void)?
    @ObservationIgnored private var saveTask: Task<Void, Never>?
    @ObservationIgnored private var isSaving = false
    /// The last save failed for lack of a connection.
    @ObservationIgnored private var isWaitingForConnection = false

    init(cloud: any StateCloud = FirestoreCloud(), folder: URL = .applicationSupportDirectory, saveDelay: Duration = .seconds(1.5)) {
        self.cloud = cloud
        self.folder = folder
        self.saveDelay = saveDelay
    }

    var hasUnsavedChanges: Bool { state != (base ?? AppState()) }

    func connect(uid: String) {
        guard self.uid != uid else { return }
        disconnect()
        #if DEBUG && targetEnvironment(simulator)
        if uid == DemoAccount.uid {
            // `uid` stays nil, so nothing is ever read from or saved to Firestore.
            state = DemoAccount.state()
            isLoaded = true
            onChange?(state)
            return
        }
        #endif
        self.uid = uid
        if let unsaved = UnsavedChanges.load(uid: uid, in: folder) {
            base = unsaved.base
            state = unsaved.local
            isLoaded = true
            onChange?(state)
        }
        stopListening = cloud.listen(uid: uid) { [weak self] in
            self?.receive($0)
        }
    }

    func disconnect() {
        if uid != nil, hasUnsavedChanges { keepUnsavedChanges() }
        stopListening?()
        stopListening = nil
        saveTask?.cancel()
        saveTask = nil
        uid = nil
        base = nil
        state = AppState()
        isLoaded = false
        isReadOnly = false
        syncError = nil
    }

    /// Changes the data and saves it after a short pause, so quick edits (typing
    /// reps) become one write.
    func update(_ change: (inout AppState) -> Void) {
        var next = state
        change(&next)
        guard next != state else { return }
        state = next
        onChange?(next)
        scheduleSave(after: saveDelay)
    }

    /// Writes pending changes now, for moments that matter such as finishing a workout
    /// or the app going to the background.
    func saveNow() async {
        saveTask?.cancel()
        saveTask = nil
        await save()
    }

    /// Deletes everything saved for this user, in the cloud and on this phone.
    func deleteAllData() async throws {
        guard let uid else { return }
        saveTask?.cancel()
        saveTask = nil
        try await cloud.delete(uid: uid)
        // Nothing is left to save, so signing out does not write a file again.
        state = AppState()
        base = nil
        UnsavedChanges.delete(uid: uid, in: folder)
        onChange?(state)
    }

    private func scheduleSave(after delay: Duration) {
        saveTask?.cancel()
        isWaitingForConnection = false
        saveTask = Task {
            try? await Task.sleep(for: delay)
            guard Task.isCancelled == false else { return }
            saveTask = nil
            await save()
        }
    }

    private func save() async {
        guard let uid, isReadOnly == false, isSaving == false, hasUnsavedChanges else { return }
        keepUnsavedChanges()
        let sent = state
        isSaving = true
        defer { isSaving = false }
        do {
            let saved = try await cloud.save(uid: uid, base: base ?? AppState(), local: sent)
            guard self.uid == uid else {
                // Signed out while saving: the file is only needed for edits made since.
                if UnsavedChanges.load(uid: uid, in: folder)?.local == sent { UnsavedChanges.delete(uid: uid, in: folder) }
                return
            }
            syncError = nil
            apply(cloudCopy: saved)
            // Edited while saving.
            if hasUnsavedChanges { scheduleSave(after: saveDelay) }
        } catch {
            guard self.uid == uid else { return }
            if Self.isTemporary(error) {
                // The edits are safe in the file. The listener saves sooner on reconnection.
                scheduleSave(after: .seconds(30))
                isWaitingForConnection = true
            } else {
                syncError = "Could not save to the cloud: \(error.localizedDescription)"
            }
        }
    }

    private func receive(_ snapshot: CloudSnapshot) {
        switch snapshot {
        case .data(let remote, let isFromCache):
            isReadOnly = false
            // The phone's own copy is only a start. It can be older than what was saved since.
            if isFromCache == false || base == nil { apply(cloudCopy: remote) }
            if isFromCache == false { confirmConnection() }
        case .missing(let isFromCache):
            // Only the server knows that an account is empty.
            if isFromCache == false {
                apply(cloudCopy: AppState())
                confirmConnection()
            }
        case .unreadable(let error):
            isReadOnly = true
            syncError = "Your saved data has a format this version cannot read, so saving is off. \(error.localizedDescription)"
        case .failed(let error):
            syncError = "Could not load your data: \(error.localizedDescription)"
        }
        isLoaded = true
    }

    /// Takes a newer cloud copy and keeps the edits that are not in it yet.
    private func apply(cloudCopy remote: AppState) {
        let merged = AppState.merged(base: base ?? AppState(), local: state, remote: remote)
        base = remote
        if merged != state {
            state = merged
            onChange?(merged)
        }
        if hasUnsavedChanges {
            keepUnsavedChanges()
        } else if let uid {
            UnsavedChanges.delete(uid: uid, in: folder)
        }
    }

    private func confirmConnection() {
        syncError = nil
        if hasUnsavedChanges, isSaving == false, saveTask == nil || isWaitingForConnection {
            scheduleSave(after: saveDelay)
        }
    }

    private func keepUnsavedChanges() {
        guard let uid else { return }
        do {
            try UnsavedChanges(base: base ?? AppState(), local: state).write(uid: uid, in: folder)
        } catch {
            syncError = "Could not keep your changes on this phone: \(error.localizedDescription)"
        }
    }

    /// No signal, or another device was saving at the same moment.
    private static func isTemporary(_ error: any Error) -> Bool {
        let error = error as NSError
        let codes: [FirestoreErrorCode.Code] = [.unavailable, .deadlineExceeded, .aborted]
        return error.domain == FirestoreErrorDomain && codes.contains { $0.rawValue == error.code }
    }
}
