import SwiftUI

/// This week at a glance: planned days and the ones already trained.
struct WeekStripView: View {
    @Environment(StateStore.self) private var store

    var body: some View {
        let days = WeekDay.currentWeek(program: store.state.program, templates: store.state.templates, history: store.state.history)
        HStack(spacing: Theme.smallSpacing) {
            ForEach(days) { day in
                WeekDayCell(day: day)
            }
        }
        .card()
    }
}
