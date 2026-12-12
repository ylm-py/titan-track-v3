import SwiftUI

/// Exercise name in orange capitals with move, swap and remove buttons.
struct ExerciseCardHeader: View {
    let exercise: LoggedExercise
    let position: ExercisePosition
    let onAction: (ExerciseAction) -> Void

    var body: some View {
        HStack(spacing: 2) {
            Text(exercise.displayName.uppercased())
                .font(AppFont.display(19, .bold, relativeTo: .headline))
                .foregroundStyle(Color.brand)
                .lineLimit(2)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityAddTraits(.isHeader)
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
