import Foundation

/// The whole `users/{uid}` document, shared with the web app.
///
/// `profile`, `activeWorkout` and `program` are always written, as null when empty:
/// the web app rejects the document when `profile` or `activeWorkout` is missing.
nonisolated struct AppState: Codable, Equatable, Sendable {
    var profile: UserProfile?
    var history: [WorkoutSession]
    var activeWorkout: WorkoutSession?
    var templates: [WorkoutTemplate]
    var bodyweightLog: [BodyweightEntry]
    var program: Program?

    private enum CodingKeys: String, CodingKey {
        case profile, history, activeWorkout, templates, bodyweightLog, program
    }

    init(
        profile: UserProfile? = nil,
        history: [WorkoutSession] = [],
        activeWorkout: WorkoutSession? = nil,
        templates: [WorkoutTemplate] = [],
        bodyweightLog: [BodyweightEntry] = [],
        program: Program? = nil
    ) {
        self.profile = profile
        self.history = history
        self.activeWorkout = activeWorkout
        self.templates = templates
        self.bodyweightLog = bodyweightLog
        self.program = program
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        profile = try container.decodeIfPresent(UserProfile.self, forKey: .profile)
        history = try container.decodeIfPresent([WorkoutSession].self, forKey: .history) ?? []
        activeWorkout = try container.decodeIfPresent(WorkoutSession.self, forKey: .activeWorkout)
        templates = try container.decodeIfPresent([WorkoutTemplate].self, forKey: .templates) ?? []
        bodyweightLog = try container.decodeIfPresent([BodyweightEntry].self, forKey: .bodyweightLog) ?? []
        program = try container.decodeIfPresent(Program.self, forKey: .program)
    }

    func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(profile, forKey: .profile)
        try container.encode(history, forKey: .history)
        try container.encode(activeWorkout, forKey: .activeWorkout)
        try container.encode(templates, forKey: .templates)
        try container.encode(bodyweightLog, forKey: .bodyweightLog)
        try container.encode(program, forKey: .program)
    }

    func template(withID id: String?) -> WorkoutTemplate? {
        guard let id else { return nil }
        return templates.first { $0.id == id }
    }
}
