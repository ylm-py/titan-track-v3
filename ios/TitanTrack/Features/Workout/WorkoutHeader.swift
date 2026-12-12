import SwiftUI

/// Elapsed time and progress at the top of the workout.
struct WorkoutHeader: View {
    @Environment(WorkoutController.self) private var workout
    let session: WorkoutSession

    var body: some View {
        Section {
            HStack {
                VStack(alignment: .leading) {
                    Text("Time")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    ElapsedTimeText(session: session, clock: workout.clock)
                        .font(.title2.bold())
                }
                Spacer()
                VStack(alignment: .trailing) {
                    Text("Sets")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    Text("\(session.finishedSetCount)/\(session.totalSetCount)")
                        .font(.title2.bold())
                        .monospacedDigit()
                }
            }
            ProgressView(value: Double(session.finishedSetCount), total: Double(max(1, session.totalSetCount)))
        }
    }
}
