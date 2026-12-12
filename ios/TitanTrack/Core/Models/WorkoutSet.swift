import Foundation

/// One set of an exercise. Matches `WorkoutSet` in the web app.
nonisolated struct WorkoutSet: Codable, Equatable, Identifiable, Sendable {
    var id: String
    var reps: Int
    var weight: Double
    var completed: Bool
    /// Ticked with 0 reps: the lifter tried and could not do it. Never counted.
    var missed: Bool?

    init(id: String = RecordID.make("set"), reps: Int = 0, weight: Double = 0, completed: Bool = false, missed: Bool? = nil) {
        self.id = id
        self.reps = reps
        self.weight = weight
        self.completed = completed
        self.missed = missed
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        reps = try container.decodeInt(forKey: .reps)
        weight = try container.decode(Double.self, forKey: .weight)
        completed = try container.decode(Bool.self, forKey: .completed)
        missed = try container.decodeIfPresent(Bool.self, forKey: .missed)
    }

    /// A set counts as training volume only when it was ticked with at least one rep.
    var isWorking: Bool { completed && reps > 0 }

    var isMissed: Bool { missed == true }
}
