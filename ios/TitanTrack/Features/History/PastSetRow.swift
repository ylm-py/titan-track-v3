import SwiftUI

struct PastSetRow: View {
    /// Nil for a warm-up.
    let number: Int?
    let set: WorkoutSet

    var body: some View {
        HStack {
            Text(number.map { "Set \($0)" } ?? "Warm-up")
                .font(AppFont.body(15))
                .foregroundStyle(Color.muted)
            Spacer()
            if set.completed && set.reps > 0 {
                Text("\(WeightFormat.kilograms(set.weight)) × \(set.reps)")
                    .font(AppFont.mono(15, .medium))
                    .foregroundStyle(set.isWarmup ? Color.muted : Color.ink)
            } else if set.isMissed || set.completed {
                Label("Missed", systemImage: "xmark.circle")
                    .foregroundStyle(Color.danger)
            } else {
                Text("Not done")
                    .foregroundStyle(.tertiary)
            }
        }
    }
}
