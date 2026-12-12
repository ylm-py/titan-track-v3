import SwiftUI

/// The exercise name with move, swap and remove actions.
struct ExerciseSectionHeader: View {
    let exercise: LoggedExercise
    let position: ExercisePosition
    let onAction: (ExerciseAction) -> Void

    var body: some View {
        HStack {
            Text(exercise.displayName)
                .font(.headline)
                .foregroundStyle(.primary)
                .textCase(nil)
            Spacer()
            Menu("Exercise options", systemImage: "ellipsis.circle") {
                Button("Move up", systemImage: "arrow.up") { onAction(.moveUp) }
                    .disabled(position.isFirst)
                Button("Move down", systemImage: "arrow.down") { onAction(.moveDown) }
                    .disabled(position.isLast)
                Button("Swap for another exercise", systemImage: "arrow.triangle.2.circlepath") { onAction(.swap) }
                Button("Remove from workout", systemImage: "trash", role: .destructive) { onAction(.remove) }
            }
            .labelStyle(.iconOnly)
            .font(.title3)
            .frame(minWidth: 44, minHeight: 44)
        }
    }
}
