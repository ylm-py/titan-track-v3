import SwiftUI

/// The start and end position of an exercise. The background is clear, so it fits both themes.
struct ExerciseDrawing: View {
    let assetName: String

    var body: some View {
        Image(assetName)
            .resizable()
            .scaledToFit()
            .accessibilityLabel("Drawing of the start and end position")
    }
}
