import SwiftUI

/// The main card on Today. Once a workout is logged today it says so, instead of
/// still showing the routine as if it were left to do.
struct TodayStatusCard: View {
    @Environment(StateStore.self) private var store
    @Environment(Navigator.self) private var navigator
    let onStart: (WorkoutTemplate) -> Void

    var body: some View {
        let state = store.state
        let weekday = WorkoutHistory.weekday(of: .now)
        let planned = state.template(withID: state.program?.day(for: weekday)?.templateId)

        if let active = state.activeWorkout, active.isEditingPast != true {
            ActiveWorkoutCard(session: active, onOpen: navigator.openWorkout)
        } else if let done = WorkoutHistory.todaysWorkout(in: state.history) {
            WorkoutDoneCard(session: done)
        } else if let planned {
            PlannedRoutineCard(template: planned, onStart: onStart)
        } else {
            RestDayCard(hasPlan: state.program != nil)
        }
    }
}
