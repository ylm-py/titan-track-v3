import SwiftUI

/// Swipe a set row left to delete it or right to copy it. Both are also in the menu of the
/// set's number, for anyone who does not swipe.
struct SwipeActionsModifier: ViewModifier {
    private static let threshold = 72.0

    let canDelete: Bool
    let onCopy: () -> Void
    let onDelete: () -> Void
    @State private var offset = 0.0

    func body(content: Content) -> some View {
        let isReady = abs(offset) >= Self.threshold
        content
            .offset(x: offset)
            .background {
                if offset != 0 {
                    HStack {
                        if offset > 0 { icon("plus.square.on.square", tint: .brand, isReady: isReady) }
                        Spacer()
                        if offset < 0 { icon("trash", tint: .danger, isReady: isReady) }
                    }
                    .frame(maxHeight: .infinity)
                    .background((offset > 0 ? Color.brand : Color.danger).opacity(0.15), in: .rect(cornerRadius: Theme.smallCornerRadius))
                }
            }
            .clipShape(.rect(cornerRadius: Theme.smallCornerRadius))
            .gesture(HorizontalPanGesture(onChanged: drag, onEnded: finish))
            .sensoryFeedback(.impact(weight: .medium), trigger: isReady) { _, new in new }
    }

    private func icon(_ name: String, tint: Color, isReady: Bool) -> some View {
        Image(systemName: name)
            .font(.system(size: 18, weight: .bold))
            .foregroundStyle(tint)
            .scaleEffect(isReady ? 1.2 : 0.9)
            .animation(.snappy(duration: 0.15), value: isReady)
            .padding(.horizontal, 24)
    }

    private func drag(to x: CGFloat) {
        offset = canDelete || x > 0 ? x : x / 6
    }

    private func finish(at x: CGFloat) {
        withAnimation(.snappy(duration: 0.25)) { offset = 0 }
        if x >= Self.threshold { onCopy() } else if x <= -Self.threshold, canDelete { onDelete() }
    }
}
