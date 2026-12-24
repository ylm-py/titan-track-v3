import SwiftUI

/// The website's card: surface fill, hairline border, rounded-2xl and the soft
/// "plate" shadow.
struct CardModifier: ViewModifier {
    var fill: Color = .surface
    var border: Color = .line
    var padding: Double = 20

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            // The shadow belongs to the fill, so text and charts inside never cast one.
            .background(fill.shadow(.drop(color: .ink.opacity(0.12), radius: 16, y: 12)), in: .rect(cornerRadius: Theme.cornerRadius))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.cornerRadius)
                    .strokeBorder(border, lineWidth: 1)
            }
    }
}

extension View {
    func card(fill: Color = .surface, border: Color = .line, padding: Double = 20) -> some View {
        modifier(CardModifier(fill: fill, border: border, padding: padding))
    }
}
