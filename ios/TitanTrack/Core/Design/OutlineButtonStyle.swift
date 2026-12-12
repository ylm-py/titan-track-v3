import SwiftUI

/// The bordered secondary button (dashed for "Add set").
struct OutlineButtonStyle: ButtonStyle {
    var dashed = false
    var tint: Color = .muted

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(AppFont.body(15, .semibold, relativeTo: .subheadline))
            .foregroundStyle(tint)
            .frame(maxWidth: .infinity, minHeight: 44)
            .background(configuration.isPressed ? Color.canvas : .clear, in: .rect(cornerRadius: Theme.smallCornerRadius))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.smallCornerRadius)
                    .strokeBorder(Color.line, style: StrokeStyle(lineWidth: 1, dash: dashed ? [5, 4] : []))
            }
    }
}
