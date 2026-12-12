import SwiftUI

/// Start and end photos with the steps, folded away until needed. Falls back to a
/// YouTube search when there is no photo for the exercise.
struct ExerciseGuideView: View {
    @Environment(ExerciseCatalog.self) private var catalog
    let exerciseID: String
    let name: String
    @State private var isExpanded = false

    var body: some View {
        DisclosureGroup(isExpanded: $isExpanded) {
            VStack(alignment: .leading, spacing: Theme.smallSpacing) {
                let photos = ExercisePhotos.urls(for: exerciseID)
                if photos.isEmpty == false {
                    HStack(spacing: Theme.smallSpacing) {
                        ForEach(photos, id: \.self) { url in
                            ExercisePhoto(url: url)
                        }
                    }
                }
                let steps = catalog.exercise(withID: exerciseID)?.steps ?? []
                ForEach(steps.enumerated(), id: \.offset) { index, step in
                    Text("\(index + 1). \(step)")
                        .font(AppFont.body(14, relativeTo: .footnote))
                        .foregroundStyle(Color.muted)
                }
                if let video = ExercisePhotos.videoSearchURL(for: name) {
                    Link(destination: video) {
                        Label("Watch a form video", systemImage: "play.rectangle")
                    }
                    .font(AppFont.body(14, .semibold, relativeTo: .footnote))
                    .foregroundStyle(Color.brand)
                }
            }
            .padding(.top, Theme.smallSpacing)
        } label: {
            Label("How to do it", systemImage: "photo.on.rectangle")
                .font(AppFont.body(14, .semibold, relativeTo: .subheadline))
                .foregroundStyle(Color.muted)
        }
        .tint(Color.muted)
        .task(id: isExpanded) {
            if isExpanded { await catalog.loadIfNeeded() }
        }
    }
}
