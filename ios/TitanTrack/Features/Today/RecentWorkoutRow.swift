import SwiftUI

struct RecentWorkoutRow: View {
    let session: WorkoutSession

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(session.name)
                    .font(AppFont.body(17, .semibold, relativeTo: .headline))
                    .foregroundStyle(Color.ink)
                Text("\(session.startDate.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day())) • \(session.durationMinutes) min")
                    .font(AppFont.body(13, relativeTo: .caption))
                    .foregroundStyle(Color.muted)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 4) {
                Text("\(session.exercises.count) ex")
                    .font(AppFont.mono(14, .medium, relativeTo: .subheadline))
                    .foregroundStyle(Color.ink)
                Text("\(session.workingSetCount) sets")
                    .font(AppFont.mono(12, .medium, relativeTo: .caption))
                    .foregroundStyle(Color.faint)
            }
        }
        .padding(Theme.spacing)
        .background(Color.surface, in: .rect(cornerRadius: Theme.mediumCornerRadius))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.mediumCornerRadius)
                .strokeBorder(Color.line, lineWidth: 1)
        }
    }
}
