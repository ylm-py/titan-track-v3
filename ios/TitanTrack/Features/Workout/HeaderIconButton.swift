import SwiftUI

/// A faint icon button that keeps a 44 pt tap area.
struct HeaderIconButton: View {
    @Environment(\.isEnabled) private var isEnabled
    let title: String
    let systemImage: String
    let action: () -> Void

    var body: some View {
        Button(title, systemImage: systemImage, action: action)
            .labelStyle(.iconOnly)
            .font(.system(size: 15, weight: .medium))
            .foregroundStyle(Color.faint)
            .opacity(isEnabled ? 1 : 0.3)
            .frame(width: 36, height: 44)
            .contentShape(.rect)
    }
}
