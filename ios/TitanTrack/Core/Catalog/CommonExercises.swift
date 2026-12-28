import Foundation

/// IDs of about 300 exercises most people know, used to rank replacements.
nonisolated enum CommonExercises {
    static let ids: Set<String> = {
        guard let url = Bundle.main.url(forResource: "common-exercises", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let ids = try? JSONDecoder().decode(Set<String>.self, from: data) else { return [] }
        return ids
    }()
}
