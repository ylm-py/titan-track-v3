import SwiftUI

struct RoutineCard: View {
    let template: WorkoutTemplate
    let canStart: Bool
    let onStart: () -> Void
    let onEdit: () -> Void
    let onDelete: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.spacing) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(template.name.uppercased())
                        .font(AppFont.display(20, .bold, relativeTo: .headline))
                        .foregroundStyle(Color.ink)
                        .lineLimit(1)
                    Label("^[\(template.exercises.count) exercise](inflect: true)", systemImage: "dumbbell")
                        .font(AppFont.body(14, relativeTo: .subheadline))
                        .foregroundStyle(Color.muted)
                    VStack(alignment: .leading, spacing: 2) {
                        ForEach(template.exercises) { exercise in
                            RoutineExerciseLine(exercise: exercise)
                        }
                    }
                    .padding(.top, 4)
                }
                Spacer(minLength: 0)
                SquareIconButton(title: "Edit \(template.name)", systemImage: "pencil", tint: .ink, action: onEdit)
                SquareIconButton(title: "Delete \(template.name)", systemImage: "trash", tint: .danger, action: onDelete)
            }
            Button(action: onStart) {
                Label("Start routine", systemImage: "play.fill")
            }
            .buttonStyle(.brandFullWidth)
            .disabled(canStart == false)
            .opacity(canStart ? 1 : 0.5)
        }
        .card()
    }
}
