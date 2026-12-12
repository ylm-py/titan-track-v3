import SwiftUI

/// "TODAY'S PLAN": today's routine, "Workout done" once trained, or a rest day.
struct TodayPlanSection: View {
    @Environment(StateStore.self) private var store
    @Environment(Navigator.self) private var navigator
    let onStart: (WorkoutTemplate) -> Void

    var body: some View {
        let state = store.state
        let planned = state.template(withID: state.program?.day(for: WorkoutHistory.weekday(of: .now))?.templateId)
        VStack(alignment: .leading, spacing: Theme.spacing) {
            SectionTitle(title: "Today's plan", actionTitle: "View week", action: openPlan)
            if let done = WorkoutHistory.todaysWorkout(in: state.history) {
                WorkoutDoneCard(session: done, onOpen: openHistory)
            } else if let planned {
                PlannedRoutineCard(programName: state.program?.name ?? "", template: planned, onStart: onStart)
            } else {
                RestDayCard(onOpen: openPlan)
            }
        }
    }

    private func openPlan() {
        navigator.selectedTab = .plan
    }

    private func openHistory() {
        navigator.selectedTab = .history
    }
}
