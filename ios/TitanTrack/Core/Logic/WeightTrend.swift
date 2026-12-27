import Foundation

/// The bodyweight change per week over the last four weeks: a straight line through the
/// weigh-ins, so one heavy dinner does not decide it. Mirrors `utils/weightTrend.ts`.
nonisolated struct WeightTrend: Equatable, Sendable {
    enum Status: Equatable {
        case onTrack, tooSlow, tooFast, driftingUp, driftingDown
    }

    static let days = 28.0

    let start: Date
    let end: Date
    /// Where the line is on `start` and `end`.
    let startWeight: Double
    let endWeight: Double
    let kilogramsPerWeek: Double

    /// Needs three weigh-ins over at least a week, else the number is mostly noise.
    init?(points: [WeightPoint], now: Date = .now) {
        let recent = points.filter { $0.date > now.addingTimeInterval(-Self.days * 86_400) && $0.date <= now }
        guard recent.count >= 3, let first = recent.first, let last = recent.last,
              last.date.timeIntervalSince(first.date) >= 6.5 * 86_400 else { return nil }
        let xs = recent.map { $0.date.timeIntervalSince(first.date) / 86_400 }
        let ys = recent.map(\.weight)
        let meanX = xs.reduce(0, +) / Double(xs.count)
        let meanY = ys.reduce(0, +) / Double(ys.count)
        let spread = xs.reduce(0) { $0 + ($1 - meanX) * ($1 - meanX) }
        let slope = zip(xs, ys).reduce(0) { $0 + ($1.0 - meanX) * ($1.1 - meanY) } / spread
        start = first.date
        end = last.date
        startWeight = meanY - slope * meanX
        endWeight = startWeight + slope * (xs.last ?? 0)
        kilogramsPerWeek = (slope * 7 * 100).rounded() / 100
    }

    func status(for pace: WeightPace) -> Status {
        if pace.min...pace.max ~= kilogramsPerWeek { return .onTrack }
        let isOver = kilogramsPerWeek > pace.max
        if pace.isHolding { return isOver ? .driftingUp : .driftingDown }
        return isOver == (pace.max > 0) ? .tooFast : .tooSlow
    }

    /// When the goal is reached at this rate, or nil when the weight is not moving
    /// towards it or it would take more than two years.
    func goalDate(for goal: Double) -> Date? {
        let left = goal - endWeight
        guard kilogramsPerWeek != 0, left / kilogramsPerWeek > 0, left / kilogramsPerWeek < 104 else { return nil }
        return end.addingTimeInterval(left / kilogramsPerWeek * 7 * 86_400)
    }
}
