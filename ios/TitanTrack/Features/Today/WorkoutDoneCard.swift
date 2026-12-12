import SwiftUI

/// Shown after today's workout is logged.
struct WorkoutDoneCard: View {
    let session: WorkoutSession

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.smallSpacing) {
            Label("Workout done", systemImage: "checkmark.seal.fill")
                .font(.subheadline.bold())
                .foregroundStyle(.green)
            Text(session.name)
                .font(.title2.bold())
            Text("\(session.workingSetCount) working sets · \(session.durationMinutes) min · \(WeightFormat.kilograms(session.volume)) lifted")
                .foregroundStyle(.secondary)
            Text("Eat well and sleep: that is when the muscle grows.")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .card()
    }
}
