import SwiftUI

/// One exercise: its records, strength over time, how to do it and every past workout.
struct ExerciseDetailView: View {
    @Environment(StateStore.self) private var store
    @Environment(ExerciseCatalog.self) private var catalog
    let route: ExerciseRoute

    var body: some View {
        let history = ExerciseHistory(exerciseID: route.id, sessions: store.state.history)
        let activation = catalog.activation(for: route.id, group: route.muscleGroup)
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: Theme.smallSpacing) {
                    Text(route.name.uppercased())
                        .font(AppFont.display(28, .bold, relativeTo: .title))
                        .foregroundStyle(Color.ink)
                        .accessibilityAddTraits(.isHeader)
                    MuscleNames(activation: activation)
                }
                if history.entries.isEmpty {
                    EmptyCard(systemImage: "chart.line.uptrend.xyaxis", title: "Nothing logged yet", message: "Records and charts start after your first workout with it.")
                } else {
                    ExerciseRecordsCard(history: history)
                    StrengthCard(history: history)
                }
                ExerciseGuideView(exerciseID: route.id, name: route.name, activation: activation, drawing: ExerciseDrawings.assetName(for: route.id))
                    .card()
                if history.entries.isEmpty == false {
                    ExerciseLogCard(entries: history.entries)
                }
            }
            .padding(Theme.spacing)
        }
        .appBackground()
        .navigationTitle("Exercise")
        .navigationBarTitleDisplayMode(.inline)
        .task { await catalog.loadIfNeeded() }
    }
}
