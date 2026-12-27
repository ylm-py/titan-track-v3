import SwiftUI

/// "Set deleted" with an Undo button, for a few seconds after a delete.
struct UndoBar: View {
    static let duration = Duration.seconds(6)

    let message: String
    let onUndo: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Text(message)
                .font(AppFont.body(15, .medium, relativeTo: .subheadline))
                .foregroundStyle(Color.ink)
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)
            Button("Undo", systemImage: "arrow.uturn.backward", action: onUndo)
                .font(AppFont.body(15, .bold, relativeTo: .subheadline))
                .foregroundStyle(Color.brand)
                .frame(minHeight: 44)
        }
        .padding(.horizontal, Theme.spacing)
        .padding(.vertical, 4)
        .background(Color.surface2, in: .rect(cornerRadius: Theme.mediumCornerRadius))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.mediumCornerRadius).strokeBorder(Color.line, lineWidth: 1)
        }
        .shadow(color: .black.opacity(0.25), radius: 12, y: 6)
        .padding(.horizontal, Theme.spacing)
        .padding(.bottom, Theme.smallSpacing)
    }
}
