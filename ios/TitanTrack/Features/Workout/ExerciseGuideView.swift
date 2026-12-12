import SwiftUI

/// Start and end photos with the steps, folded away until needed. Falls back to a
/// YouTube search when there is no photo for the exercise.
struct ExerciseGuideView: View {
    @Environment(ExerciseCatalog.self) private var catalog
    let exerciseID: String
    let name: String
    @State private var isExpanded = false

    var body: some View {
        DisclosureGroup("How to do it", isExpanded: $isExpanded) {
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
                        .font(.footnote)
                }
                if let video = ExercisePhotos.videoSearchURL(for: name) {
                    Link(destination: video) {
                        Label("Watch a form video", systemImage: "play.rectangle")
                    }
                    .font(.footnote)
                }
            }
            .padding(.top, Theme.smallSpacing)
        }
        .font(.subheadline)
        .task(id: isExpanded) {
            if isExpanded { await catalog.loadIfNeeded() }
        }
    }
}
