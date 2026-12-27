import SwiftUI

/// A large drawing of the exercise, or the body map with photos where there is none, and
/// the steps, folded away until needed.
struct ExerciseGuideView: View {
    @Environment(ExerciseCatalog.self) private var catalog
    let exerciseID: String
    let name: String
    let activation: MuscleActivation
    let drawing: String?
    @State private var isExpanded: Bool

    init(exerciseID: String, name: String, activation: MuscleActivation, drawing: String?, startsExpanded: Bool = false) {
        self.exerciseID = exerciseID
        self.name = name
        self.activation = activation
        self.drawing = drawing
        _isExpanded = State(initialValue: startsExpanded)
    }

    var body: some View {
        DisclosureGroup(isExpanded: $isExpanded) {
            VStack(alignment: .leading, spacing: Theme.smallSpacing) {
                if let drawing {
                    ExerciseDrawing(assetName: drawing)
                        .frame(maxWidth: .infinity)
                } else {
                    BodyMapPair(levels: activation.levels, height: 240)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, Theme.smallSpacing)
                    let photos = ExercisePhotos.urls(for: exerciseID)
                    if photos.isEmpty == false {
                        HStack(spacing: Theme.smallSpacing) {
                            ForEach(photos, id: \.self) { url in
                                ExercisePhoto(url: url)
                            }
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
            Label("How to do it", systemImage: "figure.strengthtraining.traditional")
                .font(AppFont.body(14, .semibold, relativeTo: .subheadline))
                .foregroundStyle(Color.muted)
        }
        .tint(Color.muted)
        .task(id: isExpanded) {
            if isExpanded { await catalog.loadIfNeeded() }
        }
    }
}
