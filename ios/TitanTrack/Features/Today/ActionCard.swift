import SwiftUI

/// A filled card button ("EMPTY WORKOUT", "RESUME").
struct ActionCard: View {
    let title: String
    let subtitle: String
    let systemImage: String
    let fill: Color
    let foreground: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.spacing) {
                Image(systemName: systemImage)
                    .font(.system(size: 22, weight: .semibold))
                    .frame(width: 48, height: 48)
                    .background(foreground.opacity(0.2), in: .rect(cornerRadius: Theme.mediumCornerRadius))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title.uppercased())
                        .font(AppFont.display(22, .bold))
                    Text(subtitle)
                        .font(AppFont.body(14, relativeTo: .subheadline))
                        .opacity(0.8)
                        .lineLimit(1)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .opacity(0.6)
                    .accessibilityHidden(true)
            }
            .foregroundStyle(foreground)
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(fill, in: .rect(cornerRadius: Theme.cornerRadius))
            .shadow(color: .ink.opacity(0.12), radius: 16, y: 12)
        }
        .buttonStyle(.press)
    }
}
