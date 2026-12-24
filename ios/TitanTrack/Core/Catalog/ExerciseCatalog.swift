import FirebaseFirestore
import Foundation

/// The exercise list used to add or swap exercises. Downloaded once from Firestore
/// (about 1,300 documents) and then kept on the phone.
@Observable
final class ExerciseCatalog {
    private(set) var exercises: [Exercise] = []
    private(set) var isLoading = false
    var loadError: String?

    @ObservationIgnored private var byID: [String: Exercise] = [:]

    private static var cacheURL: URL {
        URL.cachesDirectory.appending(path: "exercise-catalog.json")
    }

    func loadIfNeeded() async {
        guard exercises.isEmpty, isLoading == false else { return }
        if let data = try? Data(contentsOf: Self.cacheURL),
           let cached = try? JSONDecoder().decode([Exercise].self, from: data),
           cached.isEmpty == false {
            apply(cached)
            return
        }
        await refresh()
    }

    func refresh() async {
        isLoading = true
        defer { isLoading = false }
        do {
            let loaded = try await Self.download()
            apply(loaded)
            loadError = nil
            if let data = try? JSONEncoder().encode(loaded) {
                try? data.write(to: Self.cacheURL, options: .atomic)
            }
        } catch {
            loadError = "Could not load the exercise list: \(error.localizedDescription)"
        }
    }

    func exercise(withID id: String) -> Exercise? {
        byID[id]
    }

    /// Every word must appear in the name, body part, equipment or target muscle.
    func search(_ text: String) -> [Exercise] {
        let words = text.split(separator: " ").map(String.init)
        guard words.isEmpty == false else { return exercises }
        return exercises.filter { exercise in
            let haystack = "\(exercise.name) \(exercise.category) \(exercise.equipment) \(exercise.target)"
            return words.allSatisfy { haystack.localizedStandardContains($0) }
        }
    }

    #if DEBUG && targetEnvironment(simulator)
    /// Firestore only shows the full list to signed-in users.
    func useDemoExercises() {
        apply(DemoAccount.catalog)
    }
    #endif

    private func apply(_ list: [Exercise]) {
        exercises = list
        byID = Dictionary(list.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
    }

    @concurrent
    private static func download() async throws -> [Exercise] {
        let snapshot = try await Firestore.firestore().collection("exercises").getDocuments()
        return snapshot.documents
            .compactMap { CatalogParser.exercise(id: $0.documentID, data: $0.data()) }
            .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }
}
