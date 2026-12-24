import SwiftUI

/// The estimated one-rep max per workout, or the most reps for bodyweight exercises.
struct StrengthCard: View {
    let history: ExerciseHistory

    var body: some View {
        ChartCard(
            title: history.isBodyweightOnly ? "Reps over time" : "Strength over time",
            subtitle: history.isBodyweightOnly ? "Best set of each workout" : "Best estimated 1RM of each workout"
        ) {
            if history.entries.count > 1 {
                StrengthChart(entries: history.entries.reversed(), showsReps: history.isBodyweightOnly)
            } else {
                Text("Two workouts start the chart.")
                    .font(AppFont.body(15, relativeTo: .subheadline))
                    .foregroundStyle(Color.muted)
            }
        }
    }
}
