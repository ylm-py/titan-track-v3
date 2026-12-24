import FirebaseFirestore
import Foundation

/// Holds the user's data and keeps it in sync with `users/{uid}`, the same document
/// the web app reads and writes.
///
/// Firestore's offline cache keeps the data on the phone, so the app works in the
/// gym without signal and uploads when it can. Like the web app, each save writes
/// the whole document, so the last device to save wins.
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

    @ObservationIgnored private var uid: String?
    @ObservationIgnored private var listener: ListenerRegistration?
    @ObservationIgnored private var saveTask: Task<Void, Never>?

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
        listener = Self.document(for: uid).addSnapshotListener { [weak self] snapshot, error in
            self?.receive(snapshot: snapshot, error: error)
        }
    }

    func disconnect() {
        listener?.remove()
        listener = nil
        saveTask?.cancel()
        saveTask = nil
        uid = nil
        state = AppState()
        isLoaded = false
        isReadOnly = false
    }

    /// Changes the data and saves it after a short pause, so quick edits (typing
    /// reps) become one write.
    func update(_ change: (inout AppState) -> Void) {
        var next = state
        change(&next)
        guard next != state else { return }
        state = next
        onChange?(next)
        scheduleSave()
    }

    /// Writes pending changes now, for moments that matter such as finishing a workout
    /// or the app going to the background.
    func saveNow() async {
        guard saveTask != nil else { return }
        saveTask?.cancel()
        saveTask = nil
        await save()
    }

    private func scheduleSave() {
        saveTask?.cancel()
        saveTask = Task {
            try? await Task.sleep(for: .seconds(1.5))
            guard Task.isCancelled == false else { return }
            saveTask = nil
            await save()
        }
    }

    private func save() async {
        guard let uid, isLoaded, isReadOnly == false else { return }
        do {
            let data = try Firestore.Encoder().encode(state)
            try await Self.document(for: uid).setData(data)
            syncError = nil
        } catch {
            syncError = "Could not save to the cloud: \(error.localizedDescription)"
        }
    }

    private func receive(snapshot: DocumentSnapshot?, error: (any Error)?) {
        if let error {
            syncError = "Could not load your data: \(error.localizedDescription)"
            isLoaded = true
            return
        }
        guard let snapshot else { return }
        // Our own write echoing back, or local edits not saved yet: keep local data.
        if snapshot.metadata.hasPendingWrites || saveTask != nil {
            isLoaded = true
            return
        }
        guard snapshot.exists else {
            isLoaded = true
            return
        }
        do {
            let remote = try snapshot.data(as: AppState.self)
            isReadOnly = false
            isLoaded = true
            if remote != state {
                state = remote
                onChange?(remote)
            }
        } catch {
            isReadOnly = true
            isLoaded = true
            syncError = "Your saved data has a format this version cannot read, so saving is off. \(error.localizedDescription)"
        }
    }

    private static func document(for uid: String) -> DocumentReference {
        Firestore.firestore().collection("users").document(uid)
    }
}
