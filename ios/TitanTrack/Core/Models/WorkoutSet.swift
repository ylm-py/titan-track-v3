import Foundation

/// One set of an exercise. Matches `WorkoutSet` in the web app.
nonisolated struct WorkoutSet: Codable, Equatable, Identifiable, Sendable {
    var id: String
    var reps: Int
    var weight: Double
    var completed: Bool
    /// Ticked with 0 reps: the lifter tried and could not do it. Never counted.
    var missed: Bool?
    /// A lighter set before the real ones. Logged, but left out of volume, records, sets
    /// per muscle and last time's numbers.
    var warmup: Bool?

    init(id: String = RecordID.make("set"), reps: Int = 0, weight: Double = 0, completed: Bool = false, missed: Bool? = nil, warmup: Bool? = nil) {
        self.id = id
        self.reps = reps
        self.weight = weight
        self.completed = completed
        self.missed = missed
        self.warmup = warmup
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        reps = try container.decodeInt(forKey: .reps)
        weight = try container.decode(Double.self, forKey: .weight)
        completed = try container.decode(Bool.self, forKey: .completed)
        missed = try container.decodeIfPresent(Bool.self, forKey: .missed)
        warmup = try container.decodeIfPresent(Bool.self, forKey: .warmup)
    }

    /// A set counts as training volume only when it was ticked with at least one rep and
    /// is not a warm-up.
    var isWorking: Bool { completed && reps > 0 && isWarmup == false }

    var isMissed: Bool { missed == true }

    var isWarmup: Bool { warmup == true }

    /// Not ticked and not missed yet.
    var isOpen: Bool { completed == false && isMissed == false }

    /// Epley formula: a quick estimate of the most you could lift once. 0 without weight.
    var oneRepMax: Double {
        weight > 0 && reps > 0 ? weight * (1 + Double(reps) / 30) : 0
    }
}
