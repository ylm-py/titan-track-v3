import SwiftUI

struct HistoryRow: View {
    let session: WorkoutSession

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(session.name)
                .font(.headline)
            Text(session.startDate.formatted(.dateTime.weekday(.abbreviated).day().month().hour().minute()))
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Text("\(session.workingSetCount) working sets · \(session.durationMinutes) min · \(WeightFormat.kilograms(session.volume))")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }
}
