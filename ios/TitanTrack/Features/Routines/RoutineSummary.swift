import SwiftUI

/// The muscles, the whole name, the size and the last time of a routine.
struct RoutineSummary: View {
    @Environment(ExerciseCatalog.self) private var catalog
    let template: WorkoutTemplate
    /// Nil when it was never done, or was renamed since.
    let lastWorkout: WorkoutSession?
    var nameSize = 22.0

    var body: some View {
        HStack(spacing: 14) {
            BodyMapPair(levels: catalog.load(of: template).relativeLevels, height: 88)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 6) {
                Text(template.name.uppercased())
                    .font(AppFont.display(nameSize, .bold, relativeTo: .title2))
                    .foregroundStyle(Color.ink)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                VStack(alignment: .leading, spacing: 2) {
                    Text(size)
                    if let lastWorkout {
                        Text("Last: \(lastWorkout.startDate.formatted(.dateTime.day().month(.abbreviated))), \(lastWorkout.durationMinutes) min")
                    }
                }
                .font(AppFont.body(14, relativeTo: .subheadline))
                .foregroundStyle(Color.muted)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .contentShape(.rect)
    }

    private var size: String {
        let sets = template.exercises.reduce(0) { $0 + $1.targetSets }
        let count = template.exercises.count
        return "\(count) \(count == 1 ? "exercise" : "exercises") · \(sets) \(sets == 1 ? "set" : "sets")"
    }
}
