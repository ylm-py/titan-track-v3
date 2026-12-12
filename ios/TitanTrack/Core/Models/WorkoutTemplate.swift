import Foundation

/// A routine. Matches `WorkoutTemplate` in the web app.
nonisolated struct WorkoutTemplate: Codable, Equatable, Identifiable, Sendable {
    var id: String
    var name: String
    var exercises: [TemplateExercise]
    var createdAt: String

    init(id: String = RecordID.make("tpl"), name: String, exercises: [TemplateExercise] = [], createdAt: String = ISODate.string(from: .now)) {
        self.id = id
        self.name = name
        self.exercises = exercises
        self.createdAt = createdAt
    }
}
