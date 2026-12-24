import SwiftUI

/// Searches the exercise catalog to add or swap an exercise. When swapping, exercises for
/// the same muscle come first.
struct ExercisePickerView: View {
    @Environment(ExerciseCatalog.self) private var catalog
    @Environment(StateStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @AppStorage(GymEquipment.storageKey) private var gym = GymEquipment()
    let title: String
    /// The exercise being swapped.
    var replacing: LoggedExercise?
    let onPick: (Exercise) -> Void
    @State private var query = ""
    @State private var ranking: SwapRanking?

    var body: some View {
        // Swapping to an exercise that is already in the workout does nothing, so hide those.
        let taken = replacing == nil ? [] : Set(store.state.activeWorkout?.exercises.map(\.exerciseId) ?? [])
        let found = catalog.search(query).filter { gym.has($0.equipment) && taken.contains($0.id) == false }
        let replacements = ranking?.replacements(in: found) ?? []
        let others = ranking.map { ranking in found.filter { ranking.trainsSameMuscle($0) == false } } ?? found
        NavigationStack {
            List {
                if let ranking, replacements.isEmpty == false {
                    Section("Same muscle: \(ranking.current.activation.mainName.lowercased())") {
                        ForEach(replacements, content: row)
                    }
                }
                Section {
                    ForEach(others, content: row)
                } header: {
                    if replacements.isEmpty == false { Text("Other muscles") }
                }
            }
            .appBackground()
            .overlay {
                if catalog.isLoading && catalog.exercises.isEmpty {
                    ProgressView("Loading exercises")
                } else if let error = catalog.loadError, catalog.exercises.isEmpty {
                    ContentUnavailableView("Exercises unavailable", systemImage: "wifi.slash", description: Text(error))
                } else if found.isEmpty, catalog.exercises.isEmpty == false {
                    if gym == GymEquipment() {
                        ContentUnavailableView.search
                    } else {
                        ContentUnavailableView("No exercises found", systemImage: "magnifyingglass", description: Text("Some equipment is switched off under My gym."))
                    }
                }
            }
            .searchable(text: $query, prompt: "Search: dumbbell row, squat…")
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", role: .cancel, action: dismiss.callAsFunction)
                }
                ToolbarItem(placement: .primaryAction) {
                    NavigationLink {
                        EquipmentFilterView(gym: $gym)
                    } label: {
                        Label("My gym", systemImage: gym == GymEquipment() ? "line.3.horizontal.decrease" : "line.3.horizontal.decrease.circle.fill")
                    }
                }
            }
            .task {
                await catalog.loadIfNeeded()
                ranking = makeRanking()
            }
        }
    }

    private func row(_ exercise: Exercise) -> some View {
        Button { pick(exercise) } label: {
            ExercisePickerRow(exercise: exercise)
        }
        .buttonStyle(.plain)
        .listRowBackground(Color.surface)
    }

    private func makeRanking() -> SwapRanking? {
        guard let replacing, let current = catalog.exercise(withID: replacing.exerciseId) else { return nil }
        let sameMuscle = catalog.exercises.filter { $0.target == current.target }.map(\.id)
        return SwapRanking(
            current: current,
            logged: Set(WorkoutHistory.loggedExercises(in: store.state.history).map(\.exerciseId)),
            illustrated: Set(sameMuscle.filter { ExercisePhotos.hasPhotos(for: $0) || ExerciseDrawings.assetName(for: $0) != nil })
        )
    }

    private func pick(_ exercise: Exercise) {
        onPick(exercise)
        dismiss()
    }
}
