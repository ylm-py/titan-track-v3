import SwiftUI

/// The rounded panel used for cards on the Today screen.
struct CardModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(Theme.spacing)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.background.secondary, in: .rect(cornerRadius: Theme.cornerRadius))
    }
}

extension View {
    func card() -> some View {
        modifier(CardModifier())
    }
}
