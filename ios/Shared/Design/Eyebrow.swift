import SwiftUI

/// The small spaced capitals above a title, like "STRENGTH JOURNAL".
struct Eyebrow: View {
    let text: String
    var color: Color = .brand

    var body: some View {
        Text(text.uppercased())
            .font(AppFont.display(14, .semibold, relativeTo: .footnote))
            .tracking(2.5)
            .foregroundStyle(color)
    }
}
