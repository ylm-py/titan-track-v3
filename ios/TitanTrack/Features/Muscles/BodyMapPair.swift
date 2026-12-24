import SwiftUI

/// Front and back next to each other. The only picture of an exercise that every
/// exercise has, so lists look the same from top to bottom.
struct BodyMapPair: View {
    let levels: [Muscle: Double]
    let height: Double

    var body: some View {
        HStack(spacing: height * 0.06) {
            ForEach(BodySide.allCases) { side in
                BodyMapView(side: side, levels: levels)
            }
        }
        .frame(height: height)
    }
}

#Preview {
    BodyMapPair(levels: MuscleActivation(target: "lats", secondary: ["biceps", "rear deltoids"]).levels, height: 300)
}
