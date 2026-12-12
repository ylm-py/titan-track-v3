import SwiftUI

struct HomeTodayView: View {
    let status: TodayStatus
    let showsExercises: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            switch status {
            case .active(let name, let startedAt):
                Label("In progress", systemImage: "bolt.heart.fill")
                    .font(.caption.bold())
                    .foregroundStyle(.orange)
                Text(name)
                    .font(.headline)
                    .lineLimit(2)
                Spacer(minLength: 0)
                Text(startedAt, style: .timer)
                    .font(.title2.bold())
                    .monospacedDigit()
            case .done(let workout):
                Label("Done", systemImage: "checkmark.seal.fill")
                    .font(.caption.bold())
                    .foregroundStyle(.green)
                Text(workout.name)
                    .font(.headline)
                    .lineLimit(2)
                Spacer(minLength: 0)
                Text("\(workout.workingSets) sets")
                    .font(.title2.bold())
                Text("\(workout.durationMinutes) min")
                    .foregroundStyle(.secondary)
            case .planned(let name, let exercises):
                Label("Today", systemImage: "dumbbell.fill")
                    .font(.caption.bold())
                    .foregroundStyle(.orange)
                Text(name)
                    .font(.headline)
                    .lineLimit(2)
                if showsExercises {
                    ForEach(exercises.prefix(4), id: \.self) { exercise in
                        Text(exercise)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }
                Spacer(minLength: 0)
                Text("\(exercises.count) exercises")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            case .rest:
                Label("Rest day", systemImage: "bed.double.fill")
                    .font(.caption.bold())
                    .foregroundStyle(.secondary)
                Spacer(minLength: 0)
                Text("Recover")
                    .font(.title2.bold())
                Text("Eat, sleep, grow")
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}
