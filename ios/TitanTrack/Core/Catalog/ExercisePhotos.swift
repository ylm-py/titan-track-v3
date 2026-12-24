import Foundation

/// Photos from free-exercise-db (public domain), matched to catalog IDs by
/// `scripts/buildExercisePhotos.mjs`. The mapping file is a copy of
/// `frontend/public/exercise-photos.json`.
nonisolated enum ExercisePhotos {
    private static let baseURL = "https://raw.githubusercontent.com/yuhonas/free-exercise-db/main/exercises"

    private static let folders: [String: String] = {
        guard let url = Bundle.main.url(forResource: "exercise-photos", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let mapping = try? JSONDecoder().decode([String: String].self, from: data) else { return [:] }
        return mapping
    }()

    static func hasPhotos(for exerciseID: String) -> Bool {
        folders[exerciseID] != nil
    }

    /// The start and end position photos, or an empty list when there is no match.
    static func urls(for exerciseID: String) -> [URL] {
        guard let folder = folders[exerciseID] else { return [] }
        return ["0.jpg", "1.jpg"].compactMap { URL(string: "\(baseURL)/\(folder)/\($0)") }
    }

    /// A YouTube search for a form video, used when there is no photo.
    static func videoSearchURL(for name: String) -> URL? {
        var components = URLComponents(string: "https://www.youtube.com/results")
        components?.queryItems = [URLQueryItem(name: "search_query", value: "\(name) exercise form")]
        return components?.url
    }
}
