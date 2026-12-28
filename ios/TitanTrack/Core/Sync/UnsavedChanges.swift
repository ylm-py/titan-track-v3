import Foundation

/// Edits the cloud does not have yet, kept in a file so they survive closing the app
/// without signal. `base` is the cloud copy the edits started from.
nonisolated struct UnsavedChanges: Codable, Equatable, Sendable {
    var base: AppState
    var local: AppState

    static func load(uid: String, in folder: URL = .applicationSupportDirectory) -> UnsavedChanges? {
        guard let data = try? Data(contentsOf: file(for: uid, in: folder)) else { return nil }
        return try? JSONDecoder().decode(UnsavedChanges.self, from: data)
    }

    func write(uid: String, in folder: URL = .applicationSupportDirectory) throws {
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try JSONEncoder().encode(self).write(to: Self.file(for: uid, in: folder), options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
    }

    static func delete(uid: String, in folder: URL = .applicationSupportDirectory) {
        try? FileManager.default.removeItem(at: file(for: uid, in: folder))
    }

    private static func file(for uid: String, in folder: URL) -> URL {
        folder.appending(path: "unsaved-\(uid).json")
    }
}
