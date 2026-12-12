import SwiftUI

/// Add exercise, save as routine and discard, at the end of the workout.
struct WorkoutFooterButtons: View {
    let onAddExercise: () -> Void
    let onSaveRoutine: () -> Void
    let onDiscard: () -> Void
    let canSaveRoutine: Bool

    var body: some View {
        VStack(spacing: 12) {
            Button(action: onAddExercise) {
                Label("Add exercise", systemImage: "plus")
                    .font(AppFont.body(16, .bold, relativeTo: .headline))
                    .foregroundStyle(Color.brand)
                    .frame(maxWidth: .infinity, minHeight: 48)
                    .background(Color.brand.opacity(0.1), in: .rect(cornerRadius: Theme.mediumCornerRadius))
                    .overlay {
                        RoundedRectangle(cornerRadius: Theme.mediumCornerRadius).strokeBorder(Color.brand.opacity(0.2), lineWidth: 1)
                    }
            }
            .buttonStyle(.press)
            if canSaveRoutine {
                Button(action: onSaveRoutine) {
                    Label("Save as routine", systemImage: "list.bullet.clipboard")
                }
                .buttonStyle(OutlineButtonStyle())
            }
            Button("Discard workout", role: .destructive, action: onDiscard)
                .font(AppFont.body(15, .medium, relativeTo: .subheadline))
                .foregroundStyle(Color.danger)
                .frame(maxWidth: .infinity, minHeight: 44)
        }
        .padding(.top, Theme.smallSpacing)
    }
}
