import Foundation

extension WidgetSnapshot {
    static let preview = WidgetSnapshot(
        days: (0..<7).map { weekday in
            PlannedDay(
                weekday: weekday,
                routineName: weekday.isMultiple(of: 2) ? "Bulk · Upper A" : nil,
                exerciseNames: weekday.isMultiple(of: 2) ? ["Bench press", "Bent over row", "Overhead press", "Pull-up"] : []
            )
        },
        lastWorkout: nil,
        activeWorkout: nil
    )
}
