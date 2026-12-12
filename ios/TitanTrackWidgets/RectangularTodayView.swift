import SwiftUI

struct RectangularTodayView: View {
    let status: TodayStatus

    var body: some View {
        VStack(alignment: .leading) {
            switch status {
            case .active(let name, let startedAt):
                Label("In progress", systemImage: "bolt.heart")
                    .font(.headline)
                Text(name)
                Text(startedAt, style: .timer)
                    .monospacedDigit()
            case .done(let workout):
                Label("Workout done", systemImage: "checkmark.seal")
                    .font(.headline)
                Text(workout.name)
                Text("\(workout.workingSets) sets · \(workout.durationMinutes) min")
            case .planned(let name, let exercises):
                Label("Today", systemImage: "dumbbell")
                    .font(.headline)
                Text(name)
                Text("\(exercises.count) exercises")
            case .rest:
                Label("Rest day", systemImage: "bed.double")
                    .font(.headline)
                Text("Eat and recover")
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
