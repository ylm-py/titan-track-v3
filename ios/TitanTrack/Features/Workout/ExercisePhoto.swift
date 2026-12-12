import SwiftUI

struct ExercisePhoto: View {
    let url: URL

    var body: some View {
        AsyncImage(url: url) { image in
            image
                .resizable()
                .scaledToFill()
        } placeholder: {
            ProgressView()
        }
        .frame(maxWidth: .infinity)
        .frame(height: Theme.photoHeight)
        .clipShape(.rect(cornerRadius: Theme.smallCornerRadius))
        .accessibilityLabel("Exercise position photo")
    }
}
