import SwiftUI

/// Searches the exercise catalog to add or swap an exercise.
struct ExercisePickerView: View {
    @Environment(ExerciseCatalog.self) private var catalog
    @Environment(\.dismiss) private var dismiss
    let title: String
    let onPick: (Exercise) -> Void
    @State private var query = ""

    var body: some View {
        NavigationStack {
            List(catalog.search(query)) { exercise in
                Button { pick(exercise) } label: {
                    ExercisePickerRow(exercise: exercise)
                }
                .buttonStyle(.plain)
                .listRowBackground(Color.surface)
            }
            .appBackground()
            .overlay {
                if catalog.isLoading && catalog.exercises.isEmpty {
                    ProgressView("Loading exercises")
                } else if let error = catalog.loadError, catalog.exercises.isEmpty {
                    ContentUnavailableView("Exercises unavailable", systemImage: "wifi.slash", description: Text(error))
                } else if catalog.search(query).isEmpty, query.isEmpty == false {
                    ContentUnavailableView.search
                }
            }
            .searchable(text: $query, prompt: "Search: dumbbell row, squat…")
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", role: .cancel, action: dismiss.callAsFunction)
                }
            }
            .task { await catalog.loadIfNeeded() }
        }
    }

    private func pick(_ exercise: Exercise) {
        onPick(exercise)
        dismiss()
    }
}
