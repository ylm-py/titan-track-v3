import SwiftUI
import UIKit

/// Stops the screen from locking while this view is visible, unless it is switched off in
/// Profile.
struct KeepScreenOnModifier: ViewModifier {
    static let storageKey = "keepScreenOn"

    @AppStorage(Self.storageKey) private var isEnabled = true
    let isActive: Bool

    func body(content: Content) -> some View {
        content
            .onChange(of: isEnabled && isActive, initial: true) { _, isOn in
                UIApplication.shared.isIdleTimerDisabled = isOn
            }
            .onDisappear {
                UIApplication.shared.isIdleTimerDisabled = false
            }
    }
}

extension View {
    func keepScreenOn(while isActive: Bool) -> some View {
        modifier(KeepScreenOnModifier(isActive: isActive))
    }
}
