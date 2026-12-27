import SwiftUI

/// A routine in the list: enough to recognise it and start it. Everything else is on its
/// own page.
struct RoutineCard: View {
    @Environment(StateStore.self) private var store
    let template: WorkoutTemplate
    let onStart: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.spacing) {
            HStack(alignment: .top, spacing: Theme.smallSpacing) {
                NavigationLink(value: RoutineRoute(id: template.id)) {
                    RoutineSummary(template: template, lastWorkout: WorkoutHistory.last(named: template.name, in: store.state.history))
                }
                .buttonStyle(.plain)
                .accessibilityHint("Shows the whole routine")
                RoutineMenu(template: template, isOnCard: true)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(Color.muted)
            }
            if template.exercises.isEmpty == false {
                Divider().overlay(Color.line)
                VStack(alignment: .leading, spacing: Theme.spacing) {
                    ForEach(preview) { exercise in
                        NavigationLink(value: ExerciseRoute(exercise)) {
                            RoutineExerciseRow(exercise: exercise)
                        }
                        .buttonStyle(.plain)
                    }
                }
                Divider().overlay(Color.line)
                NavigationLink(value: RoutineRoute(id: template.id)) {
                    HStack {
                        Text(preview.count < template.exercises.count ? "See all \(template.exercises.count) exercises" : "See rest and notes")
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.system(size: 13, weight: .semibold))
                            .accessibilityHidden(true)
                    }
                    .font(AppFont.body(16, .semibold, relativeTo: .headline))
                    .foregroundStyle(Color.brand)
                    .frame(minHeight: 28)
                    .contentShape(.rect.inset(by: -8))
                }
                .buttonStyle(.plain)
            }
            StartRoutineButton(onStart: onStart)
        }
        .card()
    }

    /// The first three, or all four: "see all" for a single hidden one is not worth a tap.
    private var preview: ArraySlice<TemplateExercise> {
        template.exercises.prefix(template.exercises.count <= 4 ? 4 : 3)
    }
}
