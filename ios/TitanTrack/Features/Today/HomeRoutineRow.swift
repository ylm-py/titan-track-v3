import SwiftUI

struct HomeRoutineRow: View {
    @Environment(ExerciseCatalog.self) private var catalog
    let template: WorkoutTemplate
    let onStart: (WorkoutTemplate) -> Void

    var body: some View {
        HStack(spacing: 12) {
            BodyMapPair(levels: catalog.load(of: template).relativeLevels, height: 60)
            VStack(alignment: .leading, spacing: 4) {
                Text(template.name)
                    .font(AppFont.body(17, .semibold, relativeTo: .headline))
                    .foregroundStyle(Color.ink)
                    .lineLimit(1)
                Text("\(template.exercises.count) exercises")
                    .font(AppFont.mono(12, .medium, relativeTo: .caption))
                    .foregroundStyle(Color.muted)
            }
            Spacer(minLength: 0)
            Button("Start \(template.name)", systemImage: "play.fill", action: start)
                .labelStyle(.iconOnly)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Color.onBrand)
                .frame(width: 44, height: 44)
                .background(Color.brand, in: .rect(cornerRadius: Theme.smallCornerRadius))
        }
        .padding(Theme.spacing)
        .background(Color.surface, in: .rect(cornerRadius: Theme.mediumCornerRadius))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.mediumCornerRadius)
                .strokeBorder(Color.line, lineWidth: 1)
        }
    }

    private func start() {
        onStart(template)
    }
}
