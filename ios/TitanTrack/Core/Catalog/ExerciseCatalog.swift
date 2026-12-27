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

    /// The number goes up when `Exercise` gets new fields, so old copies are downloaded again.
    private static var cacheURL: URL {
        URL.cachesDirectory.appending(path: "exercise-catalog-2.json")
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

    /// What an exercise trains. Falls back to its muscle group when the catalog has not
    /// loaded or no longer has the exercise.
    func activation(for exerciseID: String, group: String?) -> MuscleActivation {
        exercise(withID: exerciseID)?.activation ?? MuscleActivation(group: group)
    }

    /// "Hamstrings · Machine", or only the muscle until the catalog is loaded.
    func muscleAndEquipment(of exercise: TemplateExercise) -> String {
        let muscle = activation(for: exercise.exerciseId, group: exercise.muscleGroup).mainName
        let equipment = self.exercise(withID: exercise.exerciseId)?.equipment.plainEquipmentName ?? ""
        return [muscle, equipment].filter { $0.isEmpty == false }.joined(separator: " · ")
    }

    /// Sets per muscle in one routine.
    func load(of template: WorkoutTemplate) -> MuscleLoad {
        var load = MuscleLoad()
        for exercise in template.exercises {
            load.add(exercise.targetSets, of: activation(for: exercise.exerciseId, group: exercise.muscleGroup))
        }
        return load
    }

    /// Working sets per muscle over several workouts.
    func load(of sessions: [WorkoutSession]) -> MuscleLoad {
        var load = MuscleLoad()
        for exercise in sessions.flatMap(\.exercises) {
            load.add(exercise.sets.count(where: \.isWorking), of: activation(for: exercise.exerciseId, group: exercise.muscleGroup))
        }
        return load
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
