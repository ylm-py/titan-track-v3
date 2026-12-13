import Foundation
import WidgetKit

/// Copies what the home screen widget shows into the App Group, and asks WidgetKit
/// to redraw only when something changed.
enum WidgetPublisher {
    static func snapshot(from state: AppState) -> WidgetSnapshot {
        let days: [WidgetSnapshot.PlannedDay] = (state.program?.days ?? []).map { day in
            let template = state.template(withID: day.templateId)
            return WidgetSnapshot.PlannedDay(
                weekday: day.weekday,
                routineName: template?.name,
                exerciseNames: template?.exercises.map(\.name) ?? []
            )
        }
        let last = state.history.max { $0.startDate < $1.startDate }
        let active = state.activeWorkout.flatMap { workout in
            workout.isEditingPast == true ? nil : WidgetSnapshot.ActiveWorkout(name: workout.name, startedAt: workout.startDate)
        }
        return WidgetSnapshot(
            days: days,
            lastWorkout: last.map {
                WidgetSnapshot.FinishedWorkout(name: $0.name, date: $0.startDate, workingSets: $0.workingSetCount, durationMinutes: $0.durationMinutes)
            },
            activeWorkout: active
        )
    }

    static func publish(_ state: AppState) {
        let snapshot = snapshot(from: state)
        guard snapshot != WidgetSnapshotStore.load() else { return }
        WidgetSnapshotStore.save(snapshot)
        WidgetCenter.shared.reloadTimelines(ofKind: AppGroup.todayWidgetKind)
    }
}
