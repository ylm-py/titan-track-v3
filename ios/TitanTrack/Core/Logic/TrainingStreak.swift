import Foundation

/// How long training has gone on without a lighter week, to say when a deload is due.
nonisolated enum TrainingStreak {
    /// Ten days off is a break too.
    static let longestGap = 10

    static func weeks(in history: [WorkoutSession], now: Date = .now, calendar: Calendar = .current) -> Int {
        var start = now
        for session in history.map({ (date: $0.startDate, isDeload: $0.isDeload) }).sorted(by: { $0.date > $1.date }) {
            let gap = calendar.dateComponents([.day], from: session.date, to: start).day ?? 0
            if session.isDeload || gap > longestGap { break }
            start = session.date
        }
        return (calendar.dateComponents([.day], from: start, to: now).day ?? 0) / 7
    }
}
