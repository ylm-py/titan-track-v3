import SwiftUI

/// Every past workout with this exercise, newest first.
struct ExerciseLogCard: View {
    let entries: [ExerciseLogEntry]

    var body: some View {
        ChartCard(title: "Past workouts") {
            VStack(alignment: .leading, spacing: 12) {
                ForEach(entries) { entry in
                    if entry.id != entries.first?.id {
                        Divider().overlay(Color.line)
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text(entry.date.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated).year()))
                                .font(AppFont.body(15, .medium, relativeTo: .subheadline))
                                .foregroundStyle(Color.ink)
                            Spacer()
                            Text(entry.workoutName)
                                .font(AppFont.body(13, relativeTo: .caption))
                                .foregroundStyle(Color.muted)
                                .lineLimit(1)
                        }
                        Text(entry.sets.map { "\(WeightFormat.number($0.weight, maxDecimals: 2))×\($0.reps)" }.joined(separator: "  "))
                            .font(AppFont.mono(14, .medium, relativeTo: .footnote))
                            .foregroundStyle(Color.muted)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityElement(children: .combine)
                }
            }
        }
    }
}
