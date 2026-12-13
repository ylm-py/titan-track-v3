import SwiftUI

struct BMIBox: View {
    let height: Double
    let weight: Double

    var body: some View {
        let metres = height / 100
        let bmi = metres > 0 ? weight / (metres * metres) : 0
        VStack(alignment: .leading, spacing: 4) {
            Text("BMI")
                .font(AppFont.body(12, .semibold, relativeTo: .caption))
                .tracking(0.8)
                .foregroundStyle(Color.faint)
            Text(bmi > 0 ? bmi.formatted(.number.precision(.fractionLength(1))) : "–")
                .font(AppFont.mono(24, .bold))
                .foregroundStyle(Color.brand)
        }
        .padding(Theme.spacing)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.surface, in: .rect(cornerRadius: Theme.cornerRadius))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.cornerRadius).strokeBorder(Color.line, lineWidth: 1)
        }
    }
}
