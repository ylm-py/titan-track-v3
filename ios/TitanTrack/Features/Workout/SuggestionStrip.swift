import SwiftUI

/// "Try 57.5 kg" with the reason, and a button that fills it in.
struct SuggestionStrip: View {
    let suggestion: WeightSuggestion
    /// Machines have fixed plates, so the exact number may not exist on them.
    let isMachine: Bool
    let onUse: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(Color.ok)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(AppFont.body(15, .semibold, relativeTo: .subheadline))
                    .foregroundStyle(Color.ink)
                Text(reason)
                    .font(AppFont.body(13, relativeTo: .caption))
                    .foregroundStyle(Color.muted)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Button("Use", action: onUse)
                .font(AppFont.body(15, .semibold, relativeTo: .subheadline))
                .foregroundStyle(Color.ok)
                .frame(minWidth: 60, minHeight: 44)
                .overlay {
                    RoundedRectangle(cornerRadius: Theme.smallCornerRadius).strokeBorder(Color.ok.opacity(0.4), lineWidth: 1)
                }
                .contentShape(.rect)
                .accessibilityLabel("Use \(WeightFormat.plates(suggestion.weight))")
        }
        .padding(.horizontal, Theme.spacing)
        .padding(.vertical, 10)
        .background(Color.ok.opacity(0.08))
    }

    private var icon: String {
        switch suggestion {
        case .increase: "arrow.up.circle.fill"
        case .lighten: "arrow.down.circle.fill"
        }
    }

    private var title: String {
        switch suggestion {
        case .increase(let weight, _): "Try \(WeightFormat.plates(weight))"
        case .lighten(let weight): "Go lighter: \(WeightFormat.plates(weight))"
        }
    }

    private var reason: String {
        switch suggestion {
        case .increase(_, let reps): "You reached \(reps.upper) reps last time.\(isMachine ? " Or the next plate up." : "")"
        case .lighten: "No extra rep in 3 workouts. Build back up from here."
        }
    }
}
