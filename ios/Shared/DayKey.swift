import Foundation

/// A local calendar day as "2026-12-29". Sorts in date order as plain text, and stays the
/// same day in another time zone. The website writes the same keys (`localDateKey`).
nonisolated enum DayKey {
    static func make(_ date: Date, calendar: Calendar = .current) -> String {
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        let pad = { (value: Int?, length: Int) in
            let text = String(value ?? 0)
            return String(repeating: "0", count: max(0, length - text.count)) + text
        }
        return "\(pad(parts.year, 4))-\(pad(parts.month, 2))-\(pad(parts.day, 2))"
    }

    /// The start of that day.
    static func date(from key: String, calendar: Calendar = .current) -> Date? {
        let parts = key.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3 else { return nil }
        return calendar.date(from: DateComponents(year: parts[0], month: parts[1], day: parts[2]))
    }
}
