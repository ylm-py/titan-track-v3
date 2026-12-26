import Foundation

/// Weigh-ins: one per day, sorted by date because the website draws them in stored order.
nonisolated extension AppState {
    /// Logs a weight for a day, today or earlier, and replaces what was logged that day.
    /// - Parameter id: the weigh-in being edited, which may move to another day.
    mutating func logBodyweight(
        _ weight: Double,
        on day: Date,
        editing id: BodyweightEntry.ID? = nil,
        now: Date = .now,
        calendar: Calendar = .current
    ) {
        guard weight > 0 else { return }
        let edited = bodyweightLog.first { $0.id == id }
        let replaced = Set(weighIns(on: day, besides: id, calendar: calendar).map(\.id))
        let date = Self.weighInDate(for: day, keeping: edited, now: now, calendar: calendar)
        let entry = BodyweightEntry(
            id: edited?.id ?? RecordID.make("bw"),
            date: date,
            weight: (weight * 100).rounded() / 100
        )
        changeBodyweightLog { log in
            log.removeAll { $0.id == entry.id || replaced.contains($0.id) }
            log.append(entry)
        }
    }

    mutating func deleteBodyweight(_ id: BodyweightEntry.ID) {
        changeBodyweightLog { log in
            log.removeAll { $0.id == id }
        }
    }

    /// What is already logged on a day, except the weigh-in being edited.
    func weighIns(on day: Date, besides id: BodyweightEntry.ID? = nil, calendar: Calendar = .current) -> [BodyweightEntry] {
        bodyweightLog.filter { entry in
            guard entry.id != id, let date = ISODate.date(from: entry.date) else { return false }
            return calendar.isDate(date, inSameDayAs: day)
        }
    }

    /// Sorts the log after a change. The profile shows the latest weigh-in, so it only
    /// changes when that one did: filling in a missed day leaves it alone.
    private mutating func changeBodyweightLog(_ change: (inout [BodyweightEntry]) -> Void) {
        let latest = bodyweightLog.max(by: Self.isEarlier)
        change(&bodyweightLog)
        bodyweightLog.sort(by: Self.isEarlier)
        if let newLatest = bodyweightLog.last, newLatest != latest {
            profile?.weight = newLatest.weight
        }
    }

    private static func isEarlier(_ first: BodyweightEntry, _ second: BodyweightEntry) -> Bool {
        (ISODate.date(from: first.date) ?? .distantPast) < (ISODate.date(from: second.date) ?? .distantPast)
    }

    /// Now for today, and midday for an earlier day, so it stays on that day in another
    /// time zone. An edited weigh-in that stays on its day keeps its time.
    private static func weighInDate(for day: Date, keeping edited: BodyweightEntry?, now: Date, calendar: Calendar) -> String {
        if let edited, let date = ISODate.date(from: edited.date), calendar.isDate(date, inSameDayAs: day) {
            return edited.date
        }
        if day >= calendar.startOfDay(for: now) {
            return ISODate.string(from: now)
        }
        return ISODate.string(from: calendar.date(bySettingHour: 12, minute: 0, second: 0, of: day) ?? day)
    }
}
