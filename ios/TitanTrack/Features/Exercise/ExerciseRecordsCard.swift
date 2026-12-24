import SwiftUI

/// The best numbers so far, each with the day it happened.
struct ExerciseRecordsCard: View {
    let history: ExerciseHistory

    var body: some View {
        ChartCard(title: "Records") {
            VStack(spacing: 12) {
                if history.isBodyweightOnly {
                    if let most = history.mostReps {
                        RecordRow(title: "Most reps", value: "\(most.set.reps)", date: most.date)
                    }
                } else {
                    if let strongest = history.strongest {
                        RecordRow(
                            title: "Best estimated 1RM",
                            detail: "from \(WeightFormat.plates(strongest.set.weight)) × \(strongest.set.reps)",
                            value: WeightFormat.kilograms(strongest.set.oneRepMax),
                            date: strongest.date
                        )
                    }
                    if let heaviest = history.heaviest {
                        Divider().overlay(Color.line)
                        RecordRow(title: "Heaviest set", value: "\(WeightFormat.plates(heaviest.set.weight)) × \(heaviest.set.reps)", date: heaviest.date)
                    }
                    if let most = history.entries.max(by: { $0.volume < $1.volume }) {
                        Divider().overlay(Color.line)
                        RecordRow(title: "Most volume in a workout", value: WeightFormat.kilograms(most.volume), date: most.date)
                    }
                }
            }
        }
    }
}
