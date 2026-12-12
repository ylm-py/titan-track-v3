import SwiftUI

struct HomeTodayView: View {
    let status: TodayStatus
    let showsExercises: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            switch status {
            case .active(let name, let startedAt):
                Label("In progress", systemImage: "bolt.heart.fill")
                    .font(AppFont.display(13, .bold, relativeTo: .caption)).textCase(.uppercase)
                    .foregroundStyle(Color.brand)
                Text(name)
                    .font(AppFont.display(19, .bold, relativeTo: .headline))
                    .textCase(.uppercase)
                    .lineLimit(2)
                Spacer(minLength: 0)
                Text(startedAt, style: .timer)
                    .font(AppFont.mono(22, .bold, relativeTo: .title2))
                    .monospacedDigit()
            case .done(let workout):
                Label("Done", systemImage: "checkmark.seal.fill")
                    .font(AppFont.display(13, .bold, relativeTo: .caption)).textCase(.uppercase)
                    .foregroundStyle(Color.ok)
                Text(workout.name)
                    .font(AppFont.display(19, .bold, relativeTo: .headline))
                    .textCase(.uppercase)
                    .lineLimit(2)
                Spacer(minLength: 0)
                Text("\(workout.workingSets) sets")
                    .font(AppFont.mono(22, .bold, relativeTo: .title2))
                Text("\(workout.durationMinutes) min")
                    .foregroundStyle(.secondary)
            case .planned(let name, let exercises):
                Label("Today", systemImage: "dumbbell.fill")
                    .font(AppFont.display(13, .bold, relativeTo: .caption)).textCase(.uppercase)
                    .foregroundStyle(Color.brand)
                Text(name)
                    .font(AppFont.display(19, .bold, relativeTo: .headline))
                    .textCase(.uppercase)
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
                    .font(AppFont.display(13, .bold, relativeTo: .caption)).textCase(.uppercase)
                    .foregroundStyle(.secondary)
                Spacer(minLength: 0)
                Text("Recover")
                    .font(AppFont.mono(22, .bold, relativeTo: .title2))
                Text("Eat, sleep, grow")
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}
