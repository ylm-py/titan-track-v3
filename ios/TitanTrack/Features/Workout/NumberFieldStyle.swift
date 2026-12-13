import SwiftUI

struct NumberFieldStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .multilineTextAlignment(.center)
            .font(AppFont.mono(17, .medium))
            .foregroundStyle(Color.ink)
            .frame(maxWidth: .infinity, minHeight: 40)
            .background(Color.surface, in: .rect(cornerRadius: 6))
            .overlay {
                RoundedRectangle(cornerRadius: 6).strokeBorder(Color.line, lineWidth: 1)
            }
    }
}
