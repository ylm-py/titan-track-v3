import SwiftUI

struct RestTimerCard: View {
    @Environment(WorkoutController.self) private var workout
    let clock: WorkoutClock
    let now: Date

    var body: some View {
        let remaining = clock.restRemaining(at: now)
        let progress = clock.restTotalSeconds > 0 ? min(1, max(0, remaining / Double(clock.restTotalSeconds))) : 0
        VStack(spacing: 0) {
            Color.brand.opacity(0.15)
                .frame(height: 4)
                .overlay(alignment: .leading) {
                    Color.brand
                        .frame(height: 4)
                        .containerRelativeFrame(.horizontal) { width, _ in width * progress }
                }
            HStack(spacing: Theme.smallSpacing) {
                Image(systemName: "timer")
                    .foregroundStyle(Color.brand)
                    .accessibilityHidden(true)
                Text(Duration.seconds(remaining.rounded(.up)), format: .time(pattern: .minuteSecond))
                    .font(AppFont.mono(24, .bold, relativeTo: .title2))
                    .foregroundStyle(Color.ink)
                    .contentTransition(.numericText(countsDown: true))
                Text(clock.isPaused ? "PAUSED" : "REST")
                    .font(AppFont.body(12, relativeTo: .caption))
                    .tracking(0.5)
                    .foregroundStyle(Color.muted)
                Spacer(minLength: 0)
                SmallTimerButton(title: "15s", systemImage: "minus", label: "Subtract 15 seconds") { workout.adjustRest(by: -15) }
                SmallTimerButton(title: "15s", systemImage: "plus", label: "Add 15 seconds") { workout.adjustRest(by: 15) }
                Button(action: workout.skipRest) {
                    Label("Skip", systemImage: "forward.end.fill")
                        .font(AppFont.body(13, .bold, relativeTo: .caption))
                        .lineLimit(1)
                        .fixedSize()
                        .foregroundStyle(Color.onBrand)
                        .padding(.horizontal, 12)
                        .frame(minHeight: 44)
                        .background(Color.brand, in: .rect(cornerRadius: Theme.smallCornerRadius))
                }
                .buttonStyle(.press)
                .accessibilityLabel("Skip rest")
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
        }
        .background(Color.surface)
        .clipShape(.rect(cornerRadius: Theme.cornerRadius))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.cornerRadius).strokeBorder(Color.brand.opacity(0.4), lineWidth: 1)
        }
        .shadow(color: .ink.opacity(0.15), radius: 16, y: 8)
    }
}
