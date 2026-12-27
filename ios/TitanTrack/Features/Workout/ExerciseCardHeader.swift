import SwiftUI

/// Exercise name in orange capitals, which opens its records, with move, swap and remove
/// buttons.
struct ExerciseCardHeader: View {
    let exercise: LoggedExercise
    let position: ExercisePosition
    let onAction: (ExerciseAction) -> Void

    var body: some View {
        HStack(spacing: 2) {
            Button { onAction(.showDetails) } label: {
                HStack(spacing: 6) {
                    Text(exercise.displayName.plainExerciseName.uppercased())
                        .font(AppFont.display(19, .bold, relativeTo: .headline))
                        .multilineTextAlignment(.leading)
                        .lineLimit(2)
                    Image(systemName: "chart.line.uptrend.xyaxis")
                        .font(.system(size: 13, weight: .semibold))
                        .accessibilityHidden(true)
                }
                .foregroundStyle(Color.brand)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityAddTraits(.isHeader)
            .accessibilityHint("Shows records and past workouts")
            HeaderIconButton(title: "Move up", systemImage: "arrow.up") { onAction(.moveUp) }
                .disabled(position.isFirst)
            HeaderIconButton(title: "Move down", systemImage: "arrow.down") { onAction(.moveDown) }
                .disabled(position.isLast)
            HeaderIconButton(title: "Swap exercise", systemImage: "arrow.triangle.2.circlepath") { onAction(.swap) }
            HeaderIconButton(title: "Remove exercise", systemImage: "trash") { onAction(.remove) }
        }
        .padding(.leading, Theme.spacing)
        .padding(.trailing, 6)
        .padding(.vertical, 6)
        .background(Color.surface2)
    }
}
