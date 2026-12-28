import Foundation

nonisolated enum FormVideo {
    /// A YouTube search for a video of the exercise.
    static func searchURL(for name: String) -> URL? {
        var components = URLComponents(string: "https://www.youtube.com/results")
        components?.queryItems = [URLQueryItem(name: "search_query", value: "\(name) exercise form")]
        return components?.url
    }
}
