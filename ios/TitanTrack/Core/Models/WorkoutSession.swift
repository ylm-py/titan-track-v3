import Foundation

/// A finished workout, or the one in progress. Matches `WorkoutSession` in the web app.
nonisolated struct WorkoutSession: Codable, Equatable, Identifiable, Sendable {
    var id: String
    /// ISO 8601 start time, kept as text so it round-trips with the web app unchanged.
    var date: String
    var name: String
    var exercises: [LoggedExercise]
    var durationMinutes: Int
    var isEditingPast: Bool?
    /// Done in a deload week, with half the sets. Left out when suggesting the next weight.
    var deload: Bool?

    init(
        id: String = RecordID.make("ws"),
        date: String = ISODate.string(from: .now),
        name: String,
        exercises: [LoggedExercise] = [],
        durationMinutes: Int = 0,
        isEditingPast: Bool? = nil,
        deload: Bool? = nil
    ) {
        self.id = id
        self.date = date
        self.name = name
        self.exercises = exercises
        self.durationMinutes = durationMinutes
        self.isEditingPast = isEditingPast
        self.deload = deload
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        date = try container.decode(String.self, forKey: .date)
        name = try container.decode(String.self, forKey: .name)
        exercises = try container.decode([LoggedExercise].self, forKey: .exercises)
        durationMinutes = try container.decodeInt(forKey: .durationMinutes)
        isEditingPast = try container.decodeIfPresent(Bool.self, forKey: .isEditingPast)
        deload = try container.decodeIfPresent(Bool.self, forKey: .deload)
    }

    var isDeload: Bool { deload == true }

    var startDate: Date { ISODate.date(from: date) ?? .now }

    var workingSetCount: Int {
        exercises.reduce(0) { total, exercise in total + exercise.sets.count(where: \.isWorking) }
    }

    var volume: Double {
        exercises.reduce(0) { total, exercise in
            total + exercise.sets.filter(\.isWorking).reduce(0) { $0 + $1.weight * Double($1.reps) }
        }
    }
}
