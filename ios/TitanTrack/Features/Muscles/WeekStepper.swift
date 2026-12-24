import SwiftUI

/// "‹ Last 7 days ›", then "‹ 11 – 17 Dec ›".
struct WeekStepper: View {
    let week: Range<Date>
    @Binding var weeksBack: Int
    /// The block of seven days with the first workout.
    let oldest: Int

    private var title: String {
        guard weeksBack > 0 else { return "Last 7 days" }
        // The range ends at midnight, so its last day is the one before.
        let lastDay = week.upperBound.addingTimeInterval(-1)
        return (week.lowerBound..<lastDay).formatted(.interval.day().month(.abbreviated))
    }

    var body: some View {
        HStack {
            HeaderIconButton(title: "Previous week", systemImage: "chevron.left") { weeksBack += 1 }
                .disabled(weeksBack >= oldest)
            Text(title)
                .font(AppFont.body(15, .semibold, relativeTo: .subheadline))
                .foregroundStyle(Color.ink)
                .frame(maxWidth: .infinity)
            HeaderIconButton(title: "Next week", systemImage: "chevron.right") { weeksBack -= 1 }
                .disabled(weeksBack == 0)
        }
        .background(Color.canvas, in: .rect(cornerRadius: Theme.smallCornerRadius))
    }
}
