import SwiftUI

/// "NEXT 7 DAYS": the plan on real dates, where one session can move, change or be skipped
/// without touching the weekly plan.
struct UpcomingDaysSection: View {
    @Environment(StateStore.self) private var store
    let program: Program
    let onChange: ((inout Program) -> Void) -> Void

    var body: some View {
        let today = Calendar.current.startOfDay(for: .now)
        let dates = (0..<7).compactMap { Calendar.current.date(byAdding: .day, value: $0, to: today) }
        VStack(alignment: .leading, spacing: Theme.spacing) {
            VStack(alignment: .leading, spacing: 4) {
                SectionTitle(title: "Next 7 days")
                Text("Can't make it? Move or skip a session here. Your weekly plan stays as it is.")
                    .font(AppFont.body(13, relativeTo: .caption))
                    .foregroundStyle(Color.muted)
            }
            VStack(spacing: Theme.smallSpacing) {
                ForEach(dates, id: \.self) { date in
                    UpcomingDayRow(
                        date: date,
                        dates: dates,
                        program: program,
                        templates: store.state.templates,
                        isDone: WorkoutHistory.todaysWorkout(in: store.state.history, now: date) != nil,
                        onChange: onChange
                    )
                }
            }
        }
    }
}
