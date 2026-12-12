import SwiftUI

/// Shown in place of today's routine once a workout is logged today.
struct WorkoutDoneCard: View {
    let session: WorkoutSession
    let onOpen: () -> Void

    var body: some View {
        Button(action: onOpen) {
            HStack(spacing: Theme.spacing) {
                IconTile(systemImage: "checkmark.circle", tint: .ok)
                VStack(alignment: .leading, spacing: 2) {
                    Text("WORKOUT DONE")
                        .font(AppFont.body(12, .semibold, relativeTo: .caption))
                        .tracking(0.5)
                        .foregroundStyle(Color.ok)
                    Text(session.name.uppercased())
                        .font(AppFont.display(22, .bold))
                        .foregroundStyle(Color.ink)
                        .lineLimit(1)
                    Text("\(session.workingSetCount) sets · \(session.durationMinutes) min · recover and refuel")
                        .font(AppFont.body(14, relativeTo: .subheadline))
                        .foregroundStyle(Color.muted)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .foregroundStyle(Color.muted)
                    .accessibilityHidden(true)
            }
            .card(fill: Color.ok.opacity(0.1), border: Color.ok.opacity(0.4))
        }
        .buttonStyle(.press)
    }
}
