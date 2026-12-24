import SwiftUI

/// "Best 1RM 61.3 kg (estimated)", or the new record once a set today beats it.
struct BestText: View {
    let history: ExerciseHistory
    let sets: [WorkoutSet]

    var body: some View {
        if let best = history.strongest, best.set.oneRepMax > 0 {
            let record = sets.filter(history.isRecord).map(\.oneRepMax).max()
            Group {
                if let record {
                    Label("New record: 1RM \(WeightFormat.kilograms(record))", systemImage: "trophy.fill")
                        .labelStyle(.titleAndIcon)
                        .foregroundStyle(Color.brand)
                        .fontWeight(.semibold)
                } else {
                    Text("Best est. 1RM: \(Text(WeightFormat.kilograms(best.set.oneRepMax)).font(AppFont.mono(13, .medium)).foregroundStyle(Color.ink))")
                        .foregroundStyle(Color.muted)
                }
            }
            .font(AppFont.body(13, relativeTo: .footnote))
            .sensoryFeedback(.success, trigger: record) { old, new in (new ?? 0) > (old ?? 0) }
        }
    }
}
