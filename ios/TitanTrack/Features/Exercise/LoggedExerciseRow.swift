import SwiftUI

struct LoggedExerciseRow: View {
    @Environment(ExerciseCatalog.self) private var catalog
    let exercise: LoggedExercise
    let history: ExerciseHistory

    var body: some View {
        HStack(spacing: 12) {
            BodyMapPair(levels: catalog.activation(for: exercise.exerciseId, group: exercise.muscleGroup).levels, height: 56)
            VStack(alignment: .leading, spacing: 2) {
                Text(exercise.displayName.plainExerciseName.uppercased())
                    .font(AppFont.display(17, .bold, relativeTo: .headline))
                    .foregroundStyle(Color.ink)
                    .multilineTextAlignment(.leading)
                Text(detail)
                    .font(AppFont.body(13, relativeTo: .caption))
                    .foregroundStyle(Color.muted)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Text(best)
                .font(AppFont.mono(15, .bold, relativeTo: .subheadline))
                .foregroundStyle(Color.brand)
            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Color.faint)
                .accessibilityHidden(true)
        }
        .card(padding: 14)
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
    }

    private var detail: String {
        let last = history.entries.first?.date.formatted(.dateTime.day().month(.abbreviated)) ?? ""
        return "\(history.entries.count) \(history.entries.count == 1 ? "workout" : "workouts") · last \(last)"
    }

    private var best: String {
        if history.isBodyweightOnly { return "\(history.mostReps?.set.reps ?? 0) reps" }
        return history.heaviest.map { WeightFormat.plates($0.set.weight) } ?? ""
    }
}
