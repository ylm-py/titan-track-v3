import SwiftUI

/// One body stat: label, big mono number, unit. Editable in edit mode.
struct StatBox: View {
    let title: String
    @Binding var value: Double
    let unit: String
    let isEditing: Bool
    var decimals = 0...1

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title.uppercased())
                .font(AppFont.body(12, .semibold, relativeTo: .caption))
                .tracking(0.8)
                .foregroundStyle(Color.faint)
            if isEditing {
                TextField(title, value: $value, format: .number)
                    .keyboardType(.decimalPad)
                    .font(AppFont.mono(20, .bold))
                    .padding(.horizontal, 8)
                    .frame(minHeight: 40)
                    .background(Color.canvas, in: .rect(cornerRadius: 6))
                    .overlay {
                        RoundedRectangle(cornerRadius: 6).strokeBorder(Color.line, lineWidth: 1)
                    }
            } else {
                Text("\(Text(value.formatted(.number.precision(.fractionLength(decimals)))).font(AppFont.mono(24, .bold)).foregroundStyle(Color.ink)) \(Text(unit).font(AppFont.body(14)).foregroundStyle(Color.faint))")
            }
        }
        .padding(Theme.spacing)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.surface, in: .rect(cornerRadius: Theme.cornerRadius))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.cornerRadius).strokeBorder(Color.line, lineWidth: 1)
        }
    }
}
