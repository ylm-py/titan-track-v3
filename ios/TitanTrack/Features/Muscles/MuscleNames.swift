import SwiftUI

/// "Chest" and "also triceps, shoulders".
struct MuscleNames: View {
    let activation: MuscleActivation

    var body: some View {
        if activation.mainName.isEmpty == false {
            VStack(alignment: .leading, spacing: 2) {
                Text(activation.mainName)
                    .font(AppFont.body(14, .semibold, relativeTo: .subheadline))
                    .foregroundStyle(Color.brand)
                if activation.helperNames.isEmpty == false {
                    Text("also \(activation.helperNames)")
                        .font(AppFont.body(13, relativeTo: .caption))
                        .foregroundStyle(Color.muted)
                        .lineLimit(2)
                }
            }
            .accessibilityElement(children: .combine)
        }
    }
}
