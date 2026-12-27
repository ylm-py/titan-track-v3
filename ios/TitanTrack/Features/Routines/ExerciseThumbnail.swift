import SwiftUI

/// The drawing of the exercise, or the body map where there is none, always in the same
/// space so the names next to it line up.
struct ExerciseThumbnail: View {
    @Environment(ExerciseCatalog.self) private var catalog
    let exerciseID: String
    let muscleGroup: String?
    let size: CGSize

    var body: some View {
        Group {
            if let drawing = ExerciseDrawings.assetName(for: exerciseID) {
                ExerciseDrawing(assetName: drawing)
            } else {
                BodyMapPair(levels: catalog.activation(for: exerciseID, group: muscleGroup).levels, height: size.height)
            }
        }
        .frame(width: size.width, height: size.height)
        .accessibilityHidden(true)
    }
}
