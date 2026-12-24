import SwiftUI

struct WeightNoteStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(AppFont.body(13, relativeTo: .footnote))
            .foregroundStyle(Color.muted)
            .padding(.horizontal, Theme.smallSpacing)
    }
}
