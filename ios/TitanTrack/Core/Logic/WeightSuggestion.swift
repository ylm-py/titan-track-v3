import Foundation

/// What to lift next time, from what happened last time. Mirrors `utils/progression.ts`
/// on the web.
nonisolated enum WeightSuggestion: Equatable, Sendable {
    /// Every set at the top weight reached the top of the target reps.
    case increase(weight: Double, reps: RepRange)
    /// Three workouts in a row at the same weight without one more rep.
    case lighten(weight: Double)

    var weight: Double {
        switch self {
        case .increase(let weight, _), .lighten(let weight): weight
        }
    }

    /// False once the set already has the suggested weight or goes further.
    func changes(_ set: WorkoutSet) -> Bool {
        switch self {
        case .increase(let weight, _): set.weight < weight
        case .lighten(let weight): set.weight > weight || set.weight == 0
        }
    }

    init?(history: ExerciseHistory, target: ExerciseTarget?, equipment: String) {
        // On an assisted machine more weight makes it easier, so none of this applies.
        guard equipment != "assisted" else { return nil }
        // A deload week is easy on purpose, so it says nothing about the next weight.
        let entries = history.entries.filter { $0.isDeload == false }
        guard let last = entries.first else { return nil }
        let top = last.topWeight
        // Pull-ups and crunches without weight: more reps are the way up, not a first plate.
        guard top > 0 else { return nil }
        let step = Self.step(for: equipment, at: top)

        // At least half of the sets at the top weight: one heavy single is not enough.
        if let reps = RepRange(target?.reps), last.openCount == 0, last.missedCount == 0,
           last.topSets.count * 2 >= last.sets.count,
           last.topSets.allSatisfy({ $0.reps >= reps.upper }) {
            self = .increase(weight: top + step, reps: reps)
            return
        }

        let recent = entries.prefix(3)
        let reps = recent.map { $0.topSets.reduce(0) { $0 + $1.reps } }
        guard recent.count == 3,
              // A workout cut short says nothing about strength.
              recent.allSatisfy({ $0.topWeight == top && $0.openCount == 0 }),
              reps[0] <= reps[1], reps[1] <= reps[2] else { return nil }
        let lighter = min((top * 0.9 / step).rounded(.down) * step, top - step)
        guard lighter > 0 else { return nil }
        self = .lighten(weight: lighter)
    }

    /// The smallest usual jump: 1.25 kg on each side of a bar, the next pair of dumbbells,
    /// or about one plate on a machine.
    static func step(for equipment: String, at weight: Double) -> Double {
        guard equipment == "dumbbell" || equipment == "kettlebell" else { return 2.5 }
        return weight < 10 ? 1 : 2
    }
}
