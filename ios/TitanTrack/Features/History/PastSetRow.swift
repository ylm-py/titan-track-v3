import SwiftUI

struct PastSetRow: View {
    let number: Int
    let set: WorkoutSet

    var body: some View {
        HStack {
            Text("Set \(number)")
                .foregroundStyle(.secondary)
            Spacer()
            if set.isWorking {
                Text("\(WeightFormat.kilograms(set.weight)) × \(set.reps)")
                    .monospacedDigit()
            } else if set.isMissed || set.completed {
                Label("Missed", systemImage: "xmark.circle")
                    .foregroundStyle(.red)
            } else {
                Text("Not done")
                    .foregroundStyle(.tertiary)
            }
        }
    }
}
