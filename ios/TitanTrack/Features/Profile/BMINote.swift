import SwiftUI

/// What the BMI number means, where it comes from, and what it is not.
struct BMINote: View {
    private static let source = URL(string: "https://www.who.int/news-room/fact-sheets/detail/obesity-and-overweight")

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("BMI is weight divided by height squared. It cannot tell muscle from fat. The numbers in this app are not medical advice: ask a doctor before a big change in weight or training.")
                .foregroundStyle(Color.faint)
            if let source = Self.source {
                Link("Source: World Health Organization", destination: source)
                    .foregroundStyle(Color.muted)
                    .underline()
            }
        }
        .font(AppFont.body(13, relativeTo: .caption))
    }
}
