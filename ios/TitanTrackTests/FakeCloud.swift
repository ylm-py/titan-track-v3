import FirebaseFirestore
import Foundation
@testable import TitanTrack

/// The cloud document in memory. Tests send its messages themselves.
final class FakeCloud: StateCloud {
    var document: AppState?
    var isOnline = true
    private(set) var saveCount = 0
    private var onChange: ((CloudSnapshot) -> Void)?

    init(document: AppState? = nil) {
        self.document = document
    }

    func listen(uid: String, onChange: @escaping (CloudSnapshot) -> Void) -> () -> Void {
        self.onChange = onChange
        return { [weak self] in self?.onChange = nil }
    }

    func save(uid: String, base: AppState, local: AppState) async throws -> AppState {
        guard isOnline else { throw NSError(domain: FirestoreErrorDomain, code: FirestoreErrorCode.unavailable.rawValue) }
        saveCount += 1
        let merged = AppState.merged(base: base, local: local, remote: document ?? AppState())
        document = merged
        return merged
    }

    func delete(uid: String) async throws {
        document = nil
    }

    func send(_ snapshot: CloudSnapshot) {
        onChange?(snapshot)
    }

    /// The server's current document.
    func sendDocument() {
        send(document.map { .data($0, isFromCache: false) } ?? .missing(isFromCache: false))
    }
}
