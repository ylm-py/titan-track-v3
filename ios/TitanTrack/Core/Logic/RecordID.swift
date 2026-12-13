import Foundation

/// Creates IDs in the same "prefix_random" shape the web app uses.
nonisolated enum RecordID {
    static func make(_ prefix: String) -> String {
        "\(prefix)_\(UUID().uuidString.lowercased())"
    }
}
