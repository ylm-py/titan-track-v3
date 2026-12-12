import SwiftUI

struct ActiveWorkoutCard: View {
    let session: WorkoutSession
    let onOpen: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.smallSpacing) {
            Label("In progress", systemImage: "bolt.heart")
                .font(.subheadline.bold())
                .foregroundStyle(.tint)
            Text(session.name)
                .font(.title2.bold())
            Text("\(session.finishedSetCount) of \(session.totalSetCount) sets done")
                .foregroundStyle(.secondary)
            Button("Resume workout", systemImage: "play.fill", action: onOpen)
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
        }
        .card()
    }
}
