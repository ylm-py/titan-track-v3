import SwiftUI

/// A number field with its unit underneath.
struct LabeledField<Field: View>: View {
    let unit: String
    @ViewBuilder let field: Field

    var body: some View {
        VStack(spacing: 2) {
            field
                .multilineTextAlignment(.center)
                .font(.title3.monospacedDigit())
                .padding(.vertical, 6)
                .background(.background.tertiary, in: .rect(cornerRadius: Theme.smallCornerRadius))
            Text(unit)
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
    }
}
