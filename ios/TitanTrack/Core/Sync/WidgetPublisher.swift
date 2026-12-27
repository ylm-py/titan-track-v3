import Foundation
import WidgetKit

/// Copies what the home screen widget shows into the App Group, and asks WidgetKit
/// to redraw only when something changed.
enum WidgetPublisher {
    static func snapshot(from state: AppState) -> WidgetSnapshot {
        let days: [WidgetSnapshot.PlannedDay] = (state.program?.days ?? []).map { day in
            plannedDay(day.weekday, template: state.template(withID: day.templateId))
        }
        let changes = (state.program?.changes ?? []).compactMap { change in
            DayKey.date(from: change.date).map { date in
                (change.date, plannedDay(WorkoutHistory.weekday(of: date), template: state.template(withID: change.templateId)))
            }
        }
        let last = state.history.max { $0.startDate < $1.startDate }
        let active = state.activeWorkout.flatMap { workout in
            workout.isEditingPast == true ? nil : WidgetSnapshot.ActiveWorkout(name: workout.name, startedAt: workout.startDate)
        }
        return WidgetSnapshot(
            days: days,
            changes: changes.isEmpty ? nil : Dictionary(changes) { _, last in last },
            lastWorkout: last.map {
                WidgetSnapshot.FinishedWorkout(name: $0.name, date: $0.startDate, workingSets: $0.workingSetCount, durationMinutes: $0.durationMinutes)
            },
            activeWorkout: active
        )
    }

    private static func plannedDay(_ weekday: Int, template: WorkoutTemplate?) -> WidgetSnapshot.PlannedDay {
        WidgetSnapshot.PlannedDay(
            weekday: weekday,
            routineName: template?.name,
            exerciseNames: template?.exercises.map(\.name.plainExerciseName) ?? []
        )
    }

    static func publish(_ state: AppState) {
        let snapshot = snapshot(from: state)
        guard snapshot != WidgetSnapshotStore.load() else { return }
        WidgetSnapshotStore.save(snapshot)
        WidgetCenter.shared.reloadTimelines(ofKind: AppGroup.todayWidgetKind)
    }
}
