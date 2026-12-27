import Foundation

nonisolated extension AppState {
    func plannedTemplate(on date: Date, calendar: Calendar = .current) -> WorkoutTemplate? {
        template(withID: program?.templateID(on: date, calendar: calendar))
    }

    /// Its plan days become rest days. Past workouts stay.
    mutating func deleteTemplate(_ id: WorkoutTemplate.ID) {
        templates.removeAll { $0.id == id }
        program?.removeTemplate(id)
    }

    func isDeload(on date: Date, calendar: Calendar = .current) -> Bool {
        program?.isDeload(on: date, calendar: calendar) ?? false
    }
}
