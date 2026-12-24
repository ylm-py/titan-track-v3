import SwiftUI

/// Switches the Progress tab between the charts and the past workouts.
struct ProgressSectionPicker: View {
    @Binding var selection: ProgressSection

    var body: some View {
        HStack(spacing: 4) {
            ForEach(ProgressSection.allCases) { section in
                let isSelected = section == selection
                Button { selection = section } label: {
                    Text(section.rawValue.uppercased())
                        .font(AppFont.display(17, .bold, relativeTo: .subheadline))
                        .tracking(0.6)
                        .foregroundStyle(isSelected ? Color.onBrand : Color.muted)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .background(isSelected ? Color.brand : .clear, in: .rect(cornerRadius: Theme.smallCornerRadius))
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .padding(4)
        .background(Color.surface, in: .rect(cornerRadius: Theme.mediumCornerRadius))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.mediumCornerRadius).strokeBorder(Color.line, lineWidth: 1)
        }
        .sensoryFeedback(.selection, trigger: selection)
    }
}
