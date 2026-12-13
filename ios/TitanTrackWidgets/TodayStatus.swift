import Foundation

/// What the widget should say for a given day.
enum TodayStatus: Equatable {
    case active(name: String, startedAt: Date)
    case done(WidgetSnapshot.FinishedWorkout)
    case planned(name: String, exercises: [String])
    case rest

    init(snapshot: WidgetSnapshot, date: Date) {
        if let active = snapshot.activeWorkout, Calendar.current.isDate(active.startedAt, inSameDayAs: date) {
            self = .active(name: active.name, startedAt: active.startedAt)
        } else if snapshot.isDone(on: date), let last = snapshot.lastWorkout {
            self = .done(last)
        } else if let day = snapshot.plannedDay(for: date), let name = day.routineName {
            self = .planned(name: name, exercises: day.exerciseNames)
        } else {
            self = .rest
        }
    }
}
