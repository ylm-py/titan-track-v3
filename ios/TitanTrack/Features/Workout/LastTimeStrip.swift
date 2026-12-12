import SwiftUI

/// "Last: 40kg × 6" from the most recent workout with this exercise.
struct LastTimeStrip: View {
    let sets: [WorkoutSet]

    var body: some View {
        HStack {
            if sets.isEmpty {
                Text("First time logging this")
                    .foregroundStyle(Color.faint)
            } else {
                Text("Last: \(Text(sets.map { "\($0.weight.formatted())kg × \($0.reps)" }.joined(separator: ", ")).font(AppFont.mono(13, .medium)).foregroundStyle(Color.ink))")
                    .foregroundStyle(Color.muted)
            }
            Spacer()
        }
        .font(AppFont.body(13, relativeTo: .footnote))
        .padding(.horizontal, Theme.spacing)
        .padding(.vertical, Theme.smallSpacing)
    }
}
