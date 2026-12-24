import SwiftUI

/// The three big numbers in one bordered band, like the website.
struct StatBand: View {
    let history: [WorkoutSession]

    var body: some View {
        let sets = history.reduce(0) { $0 + $1.workingSetCount }
        HStack(spacing: 1) {
            StatCell(title: "Total workouts", value: history.count, systemImage: "dumbbell")
            StatCell(title: "Sets logged", value: sets, systemImage: "play")
            StatCell(title: "This week", value: WorkoutHistory.workoutsThisWeek(in: history), systemImage: "flame")
        }
        .fixedSize(horizontal: false, vertical: true)
        .background(Color.line)
        .clipShape(.rect(cornerRadius: Theme.cornerRadius))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.cornerRadius)
                .strokeBorder(Color.line, lineWidth: 1)
        }
        .shadow(color: .ink.opacity(0.12), radius: 16, y: 12)
    }
}
