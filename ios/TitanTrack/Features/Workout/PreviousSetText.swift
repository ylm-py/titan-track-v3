import SwiftUI

/// Last time's weight × reps for this set. Turns green once today's ticked set beats it.
struct PreviousSetText: View {
    let previous: WorkoutSet?
    let current: WorkoutSet

    var body: some View {
        if let previous {
            let beaten = current.completed && current.beats(previous)
            Text("\(previous.weight.formatted())×\(previous.reps)")
                .font(AppFont.mono(12, .medium, relativeTo: .caption))
                .foregroundStyle(beaten ? Color.ok : Color.faint)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .accessibilityLabel(beaten
                    ? "Beat last time: \(previous.weight.formatted()) kilograms for \(previous.reps)"
                    : "Last time: \(previous.weight.formatted()) kilograms for \(previous.reps)")
        } else {
            Text("–")
                .font(AppFont.mono(12, relativeTo: .caption))
                .foregroundStyle(Color.faint)
                .accessibilityLabel("No previous set")
        }
    }
}
