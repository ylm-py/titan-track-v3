import SwiftUI

/// A small labelled box: "Reps" above "6–8".
struct RoutineFact: View {
    let title: String
    let value: String

    var body: some View {
        VStack(spacing: 2) {
            Text(title)
                .font(AppFont.body(13, relativeTo: .caption))
                .foregroundStyle(Color.muted)
            Text(value)
                .font(AppFont.body(17, .bold, relativeTo: .headline))
                .foregroundStyle(Color.ink)
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.8)
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.canvas, in: .rect(cornerRadius: Theme.smallCornerRadius))
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }
}
