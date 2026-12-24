import SwiftUI

/// The five shades of the weekly heat map with their number of sets.
struct MuscleScaleLegend: View {
    var body: some View {
        HStack(spacing: 6) {
            ForEach(MuscleShade.allCases) { shade in
                VStack(spacing: 4) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.muscle(level: shade.level))
                        .frame(height: 10)
                    Text(shade.weeklyLabel)
                        .font(AppFont.mono(11, .medium, relativeTo: .caption2))
                        .foregroundStyle(Color.muted)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
            }
        }
        .accessibilityHidden(true)
    }
}
