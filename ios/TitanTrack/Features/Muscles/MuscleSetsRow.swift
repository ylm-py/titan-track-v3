import SwiftUI

/// "Chest ▬▬▬▬ 11.5".
struct MuscleSetsRow: View {
    let entry: MuscleSets
    let most: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(entry.muscle.name)
                    .font(AppFont.body(14, .medium, relativeTo: .subheadline))
                    .foregroundStyle(Color.ink)
                Spacer()
                Text(WeightFormat.number(entry.sets))
                    .font(AppFont.mono(13, .semibold, relativeTo: .footnote))
                    .foregroundStyle(Color.ink)
            }
            ShareBar(share: entry.sets / most)
                .fill(Color.brand)
                .frame(height: 6)
                .background(Color.muscleAtRest.opacity(0.5), in: .capsule)
        }
        .accessibilityElement(children: .combine)
        .accessibilityValue("\(WeightFormat.number(entry.sets)) sets")
    }
}
