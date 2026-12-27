import Foundation

nonisolated extension AppState {
    func plannedTemplate(on date: Date, calendar: Calendar = .current) -> WorkoutTemplate? {
        template(withID: program?.templateID(on: date, calendar: calendar))
    }

    func isDeload(on date: Date, calendar: Calendar = .current) -> Bool {
        program?.isDeload(on: date, calendar: calendar) ?? false
    }
}
