import Foundation

/// The plan on real dates: the weekly routine, unless that day was changed.
nonisolated extension Program {
    static let deloadDays = 7

    func change(on date: Date, calendar: Calendar = .current) -> PlanChange? {
        let key = DayKey.make(date, calendar: calendar)
        return changes?.first { $0.date == key }
    }

    /// The routine the weekly plan has for that weekday, ignoring changes.
    func weeklyTemplateID(on date: Date, calendar: Calendar = .current) -> String? {
        day(for: WorkoutHistory.weekday(of: date, calendar: calendar))?.templateId
    }

    func templateID(on date: Date, calendar: Calendar = .current) -> String? {
        if let change = change(on: date, calendar: calendar) { return change.templateId }
        return weeklyTemplateID(on: date, calendar: calendar)
    }

    /// Plans a routine, or a rest day, on one date only. Going back to what the weekly plan
    /// says removes the change. Changes from more than a week ago are dropped.
    mutating func set(_ templateID: String?, on date: Date, now: Date = .now, calendar: Calendar = .current) {
        let key = DayKey.make(date, calendar: calendar)
        let oldest = DayKey.make(calendar.date(byAdding: .day, value: -7, to: now) ?? now, calendar: calendar)
        var next = (changes ?? []).filter { $0.date != key && $0.date >= oldest }
        if templateID != weeklyTemplateID(on: date, calendar: calendar) {
            next.append(PlanChange(date: key, templateId: templateID))
        }
        changes = next.isEmpty ? nil : next.sorted { $0.date < $1.date }
    }

    /// Moves a session to another day. When that day has a session too, they trade places.
    mutating func move(from: Date, to: Date, now: Date = .now, calendar: Calendar = .current) {
        let moved = templateID(on: from, calendar: calendar)
        let other = templateID(on: to, calendar: calendar)
        set(other, on: from, now: now, calendar: calendar)
        set(moved, on: to, now: now, calendar: calendar)
    }

    /// Forgets a deleted routine: its weekdays become rest days.
    mutating func removeTemplate(_ id: WorkoutTemplate.ID) {
        for index in days.indices where days[index].templateId == id {
            days[index].templateId = nil
            days[index].label = "Rest"
        }
        changes?.removeAll { $0.templateId == id }
        if changes?.isEmpty == true { changes = nil }
    }

    // MARK: Deload

    /// The last day of the deload week.
    func deloadEnd(calendar: Calendar = .current) -> Date? {
        deloadStart
            .flatMap { DayKey.date(from: $0, calendar: calendar) }
            .flatMap { calendar.date(byAdding: .day, value: Self.deloadDays - 1, to: $0) }
    }

    func isDeload(on date: Date, calendar: Calendar = .current) -> Bool {
        guard let deloadStart, let end = deloadEnd(calendar: calendar) else { return false }
        let key = DayKey.make(date, calendar: calendar)
        return key >= deloadStart && key <= DayKey.make(end, calendar: calendar)
    }
}
