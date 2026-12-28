/// What `StateStore` needs from the cloud, so tests can run without Firestore.
protocol StateCloud {
    /// Calls `onChange` now and after every change. Returns a function that stops it.
    func listen(uid: String, onChange: @escaping (CloudSnapshot) -> Void) -> () -> Void

    /// Reads the newest cloud copy, joins it with the local edits and writes the result,
    /// as one step that no other device can interrupt. Fails without a connection.
    func save(uid: String, base: AppState, local: AppState) async throws -> AppState

    func delete(uid: String) async throws
}
