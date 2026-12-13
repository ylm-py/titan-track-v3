import SwiftUI

/// Today's routine with a Start pill, like the website.
struct PlannedRoutineCard: View {
    let programName: String
    let template: WorkoutTemplate
    let onStart: (WorkoutTemplate) -> Void

    var body: some View {
        Button(action: start) {
            HStack(spacing: Theme.spacing) {
                IconTile(systemImage: "calendar")
                VStack(alignment: .leading, spacing: 2) {
                    Text(programName.uppercased())
                        .font(AppFont.body(12, .semibold, relativeTo: .caption))
                        .tracking(0.5)
                        .foregroundStyle(Color.brand)
                    Text(template.name.uppercased())
                        .font(AppFont.display(22, .bold))
                        .foregroundStyle(Color.ink)
                        .lineLimit(1)
                    Text("\(template.exercises.count) exercises scheduled")
                        .font(AppFont.body(14, relativeTo: .subheadline))
                        .foregroundStyle(Color.muted)
                }
                Spacer(minLength: 0)
                Label("Start", systemImage: "play.fill")
                    .font(AppFont.display(16, .bold, relativeTo: .headline))
                    .textCase(.uppercase)
                    .foregroundStyle(Color.onBrand)
                    .padding(.horizontal, 14)
                    .frame(minHeight: 40)
                    .background(Color.brand, in: .rect(cornerRadius: Theme.mediumCornerRadius))
            }
            .card(border: Color.brand.opacity(0.4))
        }
        .buttonStyle(.press)
        .accessibilityLabel("Start \(template.name)")
    }

    private func start() {
        onStart(template)
    }
}
