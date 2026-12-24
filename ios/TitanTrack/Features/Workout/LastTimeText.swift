import SwiftUI

/// "Last: 40kg × 6" from the most recent workout with this exercise.
struct LastTimeText: View {
    let sets: [WorkoutSet]

    var body: some View {
        Group {
            if sets.isEmpty {
                Text("First time logging this")
                    .foregroundStyle(Color.faint)
            } else {
                Text("Last: \(Text(sets.map { "\(WeightFormat.number($0.weight, maxDecimals: 2))kg × \($0.reps)" }.joined(separator: ", ")).font(AppFont.mono(13, .medium)).foregroundStyle(Color.ink))")
                    .foregroundStyle(Color.muted)
            }
        }
        .font(AppFont.body(13, relativeTo: .footnote))
    }
}
