import SwiftUI

struct ExercisePickerRow: View {
    let exercise: Exercise

    var body: some View {
        HStack(spacing: Theme.spacing) {
            if let photo = ExercisePhotos.urls(for: exercise.id).first {
                AsyncImage(url: photo) { image in
                    image.resizable().scaledToFill()
                } placeholder: {
                    Color.secondary.opacity(0.1)
                }
                .frame(width: 56, height: 56)
                .clipShape(.rect(cornerRadius: Theme.smallCornerRadius))
                .accessibilityHidden(true)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(exercise.name.capitalized)
                    .font(AppFont.body(17, .semibold, relativeTo: .headline))
                    .foregroundStyle(Color.ink)
                Text("\(exercise.target) · \(exercise.equipment)")
                    .font(AppFont.body(14, relativeTo: .subheadline))
                    .foregroundStyle(Color.muted)
            }
        }
        .contentShape(.rect)
    }
}
