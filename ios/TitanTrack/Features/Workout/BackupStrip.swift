import SwiftUI

/// "Machine taken?" with the planned backup: one tap swaps it in, and one tap swaps back.
struct BackupStrip: View {
    let backup: BackupExercise
    /// True after the swap, when the strip leads back to the planned exercise.
    let isSwapped: Bool
    let onSwap: () -> Void

    var body: some View {
        Button(action: onSwap) {
            HStack(spacing: 12) {
                Image(systemName: isSwapped ? "arrow.uturn.backward" : "arrow.triangle.2.circlepath")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Color.brand)
                    .accessibilityHidden(true)
                Text("\(Text(isSwapped ? "Back to " : "Machine taken? ").foregroundStyle(Color.muted))\(Text(backup.name.plainExerciseName).foregroundStyle(Color.ink))")
                    .font(AppFont.body(14, .medium, relativeTo: .subheadline))
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, Theme.spacing)
            .frame(minHeight: 44)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(isSwapped ? "Swap back to \(backup.name.plainExerciseName)" : "Machine taken? Swap to \(backup.name.plainExerciseName)")
    }
}
