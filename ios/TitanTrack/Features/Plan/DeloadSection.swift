import SwiftUI

/// Plans a lighter week: same weights, half the sets, no weight suggestions.
struct DeloadSection: View {
    @Environment(StateStore.self) private var store
    let program: Program
    let onChange: ((inout Program) -> Void) -> Void

    var body: some View {
        let today = Calendar.current.startOfDay(for: .now)
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text("DELOAD WEEK")
                    .font(AppFont.display(18, .bold, relativeTo: .headline))
                    .foregroundStyle(Color.ink)
                Text(detail(today: today))
                    .font(AppFont.body(13, relativeTo: .caption))
                    .foregroundStyle(Color.muted)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if isPlanned(today: today) {
                Button { onChange { $0.deloadStart = nil } } label: { buttonLabel("End") }
                    .accessibilityLabel("End the deload week")
            } else {
                Menu {
                    ForEach(0..<14, id: \.self) { offset in
                        if let date = Calendar.current.date(byAdding: .day, value: offset, to: today) {
                            Button(offset == 0 ? "Start today" : date.formatted(.dateTime.weekday(.wide).day().month(.abbreviated))) {
                                onChange { $0.deloadStart = DayKey.make(date) }
                            }
                        }
                    }
                } label: {
                    buttonLabel("Plan")
                }
                .accessibilityLabel("Plan a deload week")
            }
        }
        .font(AppFont.body(15, .semibold, relativeTo: .subheadline))
        .foregroundStyle(Color.brand)
        .tint(Color.brand)
        .frame(minHeight: 44)
        .card(padding: Theme.spacing)
    }

    private func buttonLabel(_ title: String) -> some View {
        Text(title)
            .frame(minWidth: 60, minHeight: 44)
            .overlay {
                RoundedRectangle(cornerRadius: Theme.smallCornerRadius).strokeBorder(Color.brand.opacity(0.4), lineWidth: 1)
            }
            .contentShape(.rect)
    }

    private func isPlanned(today: Date) -> Bool {
        program.deloadEnd().map { $0 >= today } ?? false
    }

    private func detail(today: Date) -> String {
        if isPlanned(today: today), let start = program.deloadStart.flatMap({ DayKey.date(from: $0) }), let end = program.deloadEnd() {
            let format = Date.FormatStyle.dateTime.weekday(.abbreviated).day().month(.abbreviated)
            let when = start > today ? "From \(start.formatted(format))" : "Until \(end.formatted(format))"
            return "\(when): same weights, half the sets, and no weight suggestions."
        }
        let weeks = TrainingStreak.weeks(in: store.state.history)
        if weeks >= 6 { return "\(weeks) weeks of training without a break: a good time for a lighter one." }
        return "Same weights, half the sets. Usually every 6 to 8 weeks."
    }
}
