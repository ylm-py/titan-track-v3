import SwiftUI

/// A tab's root screen: the website's sticky top bar, its background, and no system
/// navigation bar. Pushed screens still get the normal bar with a back button.
struct TopBarScreen<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        content
            .safeAreaInset(edge: .top, spacing: 0) {
                AppTopBar()
            }
            .toolbarVisibility(.hidden, for: .navigationBar)
            .appBackground()
    }
}
