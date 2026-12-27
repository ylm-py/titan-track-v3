import SwiftUI

/// Today's routine with a Start pill, like the website.
struct PlannedRoutineCard: View {
    @Environment(ExerciseCatalog.self) private var catalog
    @Environment(\.dynamicTypeSize) private var typeSize
    let programName: String
    let template: WorkoutTemplate
    let onStart: (WorkoutTemplate) -> Void

    var body: some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12))
            : AnyLayout(HStackLayout(spacing: 12))
        Button(action: start) {
            layout {
                BodyMapPair(levels: catalog.load(of: template).relativeLevels, height: 68)
                VStack(alignment: .leading, spacing: 2) {
                    Text(programName.uppercased())
                        .font(AppFont.body(12, .semibold, relativeTo: .caption))
                        .tracking(0.5)
                        .foregroundStyle(Color.brand)
                    Text(template.name.uppercased())
                        .font(AppFont.display(22, .bold))
                        .foregroundStyle(Color.ink)
                        .multilineTextAlignment(.leading)
                        .lineLimit(2)
                    Text("\(template.exercises.count) exercises")
                        .font(AppFont.body(14, relativeTo: .subheadline))
                        .foregroundStyle(Color.muted)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Label("Start", systemImage: "play.fill")
                    .font(AppFont.display(16, .bold, relativeTo: .headline))
                    .textCase(.uppercase)
                    .fixedSize()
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
