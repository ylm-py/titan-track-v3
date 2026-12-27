import SwiftUI

struct HistoryCard: View {
    let session: WorkoutSession
    let canEdit: Bool
    let onEdit: () -> Void
    let onDelete: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.spacing) {
            HStack(alignment: .top, spacing: Theme.smallSpacing) {
                NavigationLink(value: session.id) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(session.name.uppercased())
                            .font(AppFont.display(20, .bold, relativeTo: .headline))
                            .foregroundStyle(Color.ink)
                            .multilineTextAlignment(.leading)
                        HStack(spacing: Theme.spacing) {
                            Label(session.startDate.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day()), systemImage: "calendar")
                            Label("\(session.durationMinutes) min", systemImage: "clock")
                        }
                        .font(AppFont.body(14, relativeTo: .subheadline))
                        .foregroundStyle(Color.muted)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        if session.isDeload {
                            Text("Deload week")
                                .font(AppFont.body(13, .medium, relativeTo: .caption))
                                .foregroundStyle(Color.brand)
                        }
                    }
                }
                .buttonStyle(.plain)
                Spacer(minLength: 0)
                ShareLink(item: WorkoutShareText.make(for: session)) {
                    Image(systemName: "square.and.arrow.up")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(Color.ink)
                        .frame(width: 44, height: 44)
                        .background(Color.canvas, in: .rect(cornerRadius: Theme.smallCornerRadius))
                        .overlay {
                            RoundedRectangle(cornerRadius: Theme.smallCornerRadius).strokeBorder(Color.line, lineWidth: 1)
                        }
                }
                .accessibilityLabel("Share workout")
                SquareIconButton(title: "Edit workout", systemImage: "pencil", tint: .brand, action: onEdit)
                    .disabled(canEdit == false)
                SquareIconButton(title: "Delete workout", systemImage: "trash", tint: .danger, action: onDelete)
            }
            Divider().overlay(Color.line)
            VStack(spacing: Theme.smallSpacing) {
                ForEach(session.exercises) { exercise in
                    HistoryExerciseLine(exercise: exercise)
                }
            }
        }
        .card()
    }
}
