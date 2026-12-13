import Foundation

/// Coaching targets for one exercise in a routine. Empty fields are left out of the
/// document, the same way the web app does it.
nonisolated struct ExerciseTarget: Codable, Equatable, Hashable, Sendable {
    /// Free text such as "5–7" or "10 each leg".
    var reps: String?
    var restSeconds: Int?
    /// For example "start 40–50 kg".
    var note: String?

    init(reps: String? = nil, restSeconds: Int? = nil, note: String? = nil) {
        self.reps = reps
        self.restSeconds = restSeconds
        self.note = note
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        reps = try container.decodeIfPresent(String.self, forKey: .reps)
        restSeconds = try container.decodeIntIfPresent(forKey: .restSeconds)
        note = try container.decodeIfPresent(String.self, forKey: .note)
    }

    /// Trims text, drops empty or invalid values. Mirrors `cleanTarget` on the web.
    var cleaned: ExerciseTarget {
        let trimmedReps = reps?.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedNote = note?.trimmingCharacters(in: .whitespacesAndNewlines)
        return ExerciseTarget(
            reps: trimmedReps?.isEmpty == false ? trimmedReps : nil,
            restSeconds: (restSeconds ?? 0) > 0 ? restSeconds : nil,
            note: trimmedNote?.isEmpty == false ? trimmedNote : nil
        )
    }

    var isEmpty: Bool { reps == nil && restSeconds == nil && note == nil }
}
