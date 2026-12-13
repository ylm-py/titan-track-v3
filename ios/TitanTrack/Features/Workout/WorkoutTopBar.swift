import SwiftUI

/// The sticky workout header: name, running time, pause and the green Finish button.
struct WorkoutTopBar: View {
    @Environment(WorkoutController.self) private var workout
    let session: WorkoutSession
    let onMinimize: () -> Void
    let onFinish: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Button("Minimize", systemImage: "chevron.down", action: onMinimize)
                .labelStyle(.iconOnly)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(Color.ink)
                .frame(width: 44, height: 44)
            VStack(alignment: .leading, spacing: 0) {
                Text(session.name.uppercased())
                    .font(AppFont.display(21, .bold, relativeTo: .headline))
                    .foregroundStyle(Color.ink)
                    .lineLimit(1)
                HStack(spacing: 6) {
                    ElapsedTimeText(session: session, clock: workout.clock)
                    Text("· \(session.finishedSetCount)/\(session.totalSetCount) sets")
                }
                .font(AppFont.mono(13, .medium, relativeTo: .footnote))
                .foregroundStyle(Color.brand)
            }
            Spacer(minLength: 0)
            if session.isEditingPast != true {
                Button(workout.clock?.isPaused == true ? "Resume" : "Pause",
                       systemImage: workout.clock?.isPaused == true ? "play.fill" : "pause.fill",
                       action: workout.togglePause)
                    .labelStyle(.iconOnly)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Color.ink)
                    .frame(width: 44, height: 44)
                    .background(Color.surface, in: .rect(cornerRadius: Theme.smallCornerRadius))
                    .overlay {
                        RoundedRectangle(cornerRadius: Theme.smallCornerRadius).strokeBorder(Color.line, lineWidth: 1)
                    }
            }
            Button(action: onFinish) {
                Label("Finish", systemImage: "checkmark")
                    .font(AppFont.body(15, .semibold, relativeTo: .subheadline))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 14)
                    .frame(minHeight: 44)
                    .background(Color.ok, in: .rect(cornerRadius: Theme.smallCornerRadius))
            }
            .buttonStyle(.press)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(.ultraThinMaterial)
        .background(Color.canvas.opacity(0.9))
        .overlay(alignment: .bottom) {
            Color.line.frame(height: 1)
        }
    }
}
