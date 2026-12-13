import SwiftUI

/// A photo that always fits the width it is given. The image is drawn in an overlay,
/// so a wide photo cannot push the layout wider than the screen.
struct ExercisePhoto: View {
    let url: URL

    var body: some View {
        Color.surface2
            .frame(height: Theme.photoHeight)
            .overlay {
                AsyncImage(url: url) { image in
                    image
                        .resizable()
                        .scaledToFill()
                } placeholder: {
                    ProgressView()
                }
            }
            .clipShape(.rect(cornerRadius: Theme.smallCornerRadius))
            .accessibilityLabel("Exercise position photo")
    }
}
