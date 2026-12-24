import SwiftUI

/// One side of the body with trained muscles lit up. Decorative: the views around it name
/// the muscles in text.
struct BodyMapView: View {
    let side: BodySide
    /// 0 (at rest) to 1 (full brand color).
    let levels: [Muscle: Double]

    var body: some View {
        Canvas { context, size in
            let scale = size.height / BodyArtwork.size.height
            context.scaleBy(x: scale, y: scale)
            for shape in BodyArtwork.shapes(for: side) {
                let level = shape.muscle.flatMap { levels[$0] } ?? 0
                context.fill(shape.path, with: .color(.muscle(level: level)))
            }
        }
        .aspectRatio(BodyArtwork.size.width / BodyArtwork.size.height, contentMode: .fit)
        .accessibilityHidden(true)
    }
}
