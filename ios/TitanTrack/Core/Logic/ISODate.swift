import Foundation

/// ISO 8601 dates as JavaScript writes them: `2026-12-12T09:30:00.000Z`.
nonisolated enum ISODate {
    private static let withFraction = Date.ISO8601FormatStyle(includingFractionalSeconds: true)
    private static let plain = Date.ISO8601FormatStyle()

    static func string(from date: Date) -> String {
        withFraction.format(date)
    }

    static func date(from string: String) -> Date? {
        (try? withFraction.parse(string)) ?? (try? plain.parse(string))
    }
}
