import SwiftUI

/// The whole routine: every exercise with its drawing, sets, reps, rest and note.
struct RoutineDetailView: View {
    @Environment(StateStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let id: WorkoutTemplate.ID
    let onStart: (WorkoutTemplate) -> Void

    var body: some View {
        let template = store.state.template(withID: id)
        ScrollView {
            if let template {
                VStack(alignment: .leading, spacing: Theme.spacing) {
                    RoutineSummary(template: template, lastWorkout: WorkoutHistory.last(named: template.name, in: store.state.history), nameSize: 28)
                        .accessibilityElement(children: .combine)
                        .accessibilityAddTraits(.isHeader)
                        .padding(.bottom, Theme.smallSpacing)
                    ForEach(template.exercises.enumerated(), id: \.element.id) { index, exercise in
                        RoutineExerciseCard(number: index + 1, exercise: exercise)
                    }
                }
                .padding(Theme.spacing)
            }
        }
        .safeAreaBar(edge: .bottom, spacing: 0) {
            if let template {
                StartRoutineButton { onStart(template) }
                    .padding(.horizontal, Theme.spacing)
                    .padding(.vertical, Theme.smallSpacing)
            }
        }
        .appBackground()
        .toolbarVisibility(.hidden, for: .tabBar)
        .navigationTitle("Routine")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if let template {
                ToolbarItem(placement: .primaryAction) {
                    RoutineMenu(template: template)
                }
            }
        }
        .onChange(of: template == nil) { _, isDeleted in
            if isDeleted { dismiss() }
        }
    }
}
