import FirebaseFirestore
import Foundation

/// The `users/{uid}` document, the same one the website reads and writes.
struct FirestoreCloud: StateCloud {
    func listen(uid: String, onChange: @escaping (CloudSnapshot) -> Void) -> () -> Void {
        // Metadata changes tell when the connection comes back, to save waiting edits.
        let listener = Self.document(for: uid).addSnapshotListener(includeMetadataChanges: true) { snapshot, error in
            if let error {
                onChange(.failed(error))
            } else if let snapshot {
                onChange(Self.message(from: snapshot))
            }
        }
        return { listener.remove() }
    }

    func save(uid: String, base: AppState, local: AppState) async throws -> AppState {
        try await Self.commit(uid: uid, base: base, local: local)
    }

    func delete(uid: String) async throws {
        try await Self.remove(uid: uid)
    }

    private static func message(from snapshot: DocumentSnapshot) -> CloudSnapshot {
        let isFromCache = snapshot.metadata.isFromCache
        guard snapshot.exists else { return .missing(isFromCache: isFromCache) }
        do {
            return .data(try snapshot.data(as: AppState.self), isFromCache: isFromCache)
        } catch {
            return .unreadable(error)
        }
    }

    @concurrent
    private static func commit(uid: String, base: AppState, local: AppState) async throws -> AppState {
        let document = document(for: uid)
        let result = try await Firestore.firestore().runTransaction { transaction, failure in
            do {
                let snapshot = try transaction.getDocument(document)
                let remote = snapshot.exists ? try snapshot.data(as: AppState.self) : AppState()
                let merged = AppState.merged(base: base, local: local, remote: remote)
                if merged != remote || snapshot.exists == false {
                    transaction.setData(try Firestore.Encoder().encode(merged), forDocument: document)
                }
                return merged
            } catch {
                failure?.pointee = error as NSError
                return nil
            }
        }
        guard let merged = result as? AppState else { throw CocoaError(.coderReadCorrupt) }
        return merged
    }

    /// A plain delete would wait forever without a connection. A transaction fails.
    @concurrent
    private static func remove(uid: String) async throws {
        let document = document(for: uid)
        _ = try await Firestore.firestore().runTransaction { transaction, _ in
            transaction.deleteDocument(document)
            return nil
        }
    }

    private nonisolated static func document(for uid: String) -> DocumentReference {
        Firestore.firestore().collection("users").document(uid)
    }
}
