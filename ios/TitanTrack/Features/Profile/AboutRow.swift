import SwiftUI

struct AboutRow: View {
    let title: String
    let systemImage: String

    var body: some View {
        HStack {
            Text(title)
                .foregroundStyle(Color.ink)
            Spacer()
            Image(systemName: systemImage)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Color.faint)
                .accessibilityHidden(true)
        }
        .font(AppFont.body(15, .semibold, relativeTo: .subheadline))
        .frame(minHeight: 44)
        .contentShape(.rect)
    }
}
