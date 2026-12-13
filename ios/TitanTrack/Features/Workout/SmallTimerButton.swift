import SwiftUI

/// "− 15s" and "+ 15s" on the rest timer.
struct SmallTimerButton: View {
    let title: String
    let systemImage: String
    let label: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 1) {
                Image(systemName: systemImage)
                    .font(.system(size: 10, weight: .bold))
                Text(title)
            }
            .font(AppFont.body(12, .semibold, relativeTo: .caption))
            .lineLimit(1)
            .fixedSize()
            .foregroundStyle(Color.muted)
            .padding(.horizontal, 8)
            .frame(minHeight: 44)
            .background(Color.canvas, in: .rect(cornerRadius: Theme.smallCornerRadius))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.smallCornerRadius).strokeBorder(Color.line, lineWidth: 1)
            }
        }
        .buttonStyle(.press)
        .accessibilityLabel(label)
    }
}
