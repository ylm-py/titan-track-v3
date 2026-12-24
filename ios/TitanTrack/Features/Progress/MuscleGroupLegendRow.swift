import SwiftUI

/// "● Legs   48 sets   41%".
struct MuscleGroupLegendRow: View {
    let count: MuscleGroupCount
    let total: Int

    var body: some View {
        HStack(spacing: Theme.smallSpacing) {
            Circle()
                .fill(count.group.color)
                .frame(width: 10, height: 10)
                .accessibilityHidden(true)
            Text(count.group.rawValue)
                .font(AppFont.body(15, .medium, relativeTo: .subheadline))
                .foregroundStyle(Color.ink)
            Spacer()
            Text("^[\(count.sets) set](inflect: true)")
                .font(AppFont.mono(13, .medium, relativeTo: .footnote))
                .foregroundStyle(Color.muted)
            Text(Double(count.sets) / Double(total), format: .percent.precision(.fractionLength(0)))
                .font(AppFont.mono(13, .semibold, relativeTo: .footnote))
                .foregroundStyle(Color.ink)
                .frame(minWidth: 44, alignment: .trailing)
        }
        .accessibilityElement(children: .combine)
    }
}
