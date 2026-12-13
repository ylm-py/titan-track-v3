import SwiftUI

/// The small bordered square button used for edit and delete on the website.
struct SquareIconButton: View {
    let title: String
    let systemImage: String
    var tint: Color = .ink
    let action: () -> Void

    var body: some View {
        Button(title, systemImage: systemImage, action: action)
            .labelStyle(.iconOnly)
            .font(.system(size: 15, weight: .medium))
            .foregroundStyle(tint)
            .frame(width: 44, height: 44)
            .background(Color.canvas, in: .rect(cornerRadius: Theme.smallCornerRadius))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.smallCornerRadius).strokeBorder(Color.line, lineWidth: 1)
            }
            .buttonStyle(.press)
    }
}
