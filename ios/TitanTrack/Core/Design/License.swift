import Foundation

/// One licence text and everything in the app that uses it. The file is written by
/// `scripts/buildLicenses.mjs`.
nonisolated struct License: Decodable, Identifiable, Sendable {
    let names: [String]
    let text: String

    var id: String { names.joined(separator: ", ") }

    static func load() -> [License] {
        guard let url = Bundle.main.url(forResource: "licenses", withExtension: "json"),
              let data = try? Data(contentsOf: url) else { return [] }
        return (try? JSONDecoder().decode([License].self, from: data)) ?? []
    }
}
