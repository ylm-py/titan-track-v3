import SwiftUI

/// "4x barbell bench press   3/4 sets", green when every set counted.
struct HistoryExerciseLine: View {
    let exercise: LoggedExercise

    var body: some View {
        let working = exercise.sets.count(where: \.isWorking)
        let planned = exercise.workSets.count
        let complete = working == planned
        HStack {
            Text("\(planned)x \(exercise.displayName.plainExerciseName)")
                .font(AppFont.body(14, .medium, relativeTo: .subheadline))
                .foregroundStyle(Color.muted)
                .lineLimit(1)
            Spacer()
            Text("\(working)/\(planned) sets")
                .font(AppFont.body(12, relativeTo: .caption))
                .foregroundStyle(complete ? Color.ok : Color.muted)
                .padding(.horizontal, 8)
                .padding(.vertical, 2)
                .background(complete ? Color.ok.opacity(0.1) : Color.surface2, in: .capsule)
        }
    }
}
