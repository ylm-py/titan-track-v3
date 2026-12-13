import SwiftUI

struct PastSetRow: View {
    let number: Int
    let set: WorkoutSet

    var body: some View {
        HStack {
            Text("Set \(number)")
                .font(AppFont.body(15))
                .foregroundStyle(Color.muted)
            Spacer()
            if set.isWorking {
                Text("\(WeightFormat.kilograms(set.weight)) × \(set.reps)")
                    .font(AppFont.mono(15, .medium))
                    .foregroundStyle(Color.ink)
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
