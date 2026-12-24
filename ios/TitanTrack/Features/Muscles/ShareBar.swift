import SwiftUI

/// A rounded bar that fills a share (0 to 1) of the width.
struct ShareBar: Shape {
    var share: Double

    nonisolated func path(in rect: CGRect) -> Path {
        let width = max(rect.height, rect.width * min(max(share, 0), 1))
        return Path(roundedRect: CGRect(x: rect.minX, y: rect.minY, width: width, height: rect.height), cornerRadius: rect.height / 2)
    }
}
